using { cuid, managed } from '@sap/cds/common';

namespace vendorgovernance;

// =====================================================================
// SECTION 1: Mirrored S/4HANA Business Partner structure
// Source of truth (target): API_BUSINESS_PARTNER (API Business Hub Sandbox)
// v1 status: LOCAL CSV ONLY. The sandbox does not permit merge/obsolete
// writes on A_BusinessPartner, and SAP itself has no true "merge" operation
// for Business Partners (the documented workaround is setting a record to
// obsolete, never delete/merge). Field names, keys and entity boundaries
// below intentionally match the real OData entities 1:1, so persistence
// can later be swapped for a live read against the sandbox / a real system
// without touching the model shape, the matching logic, or the UI.
// Supplier role data (payment terms, purchasing org) is deliberately
// excluded from v1 — it is not an identity signal for duplicate detection.
// =====================================================================

entity BusinessPartners {
  key BusinessPartner        : String(10);  // BP number, e.g. '1000075'
      BusinessPartnerCategory : String(1);  // '1' Person, '2' Group, '3' Organization
      BusinessPartnerFullName : String(81);
      OrganizationBPName1     : String(40); // primary org name line — main matching field
      OrganizationBPName2     : String(40);
      SearchTerm1             : String(20);
      SearchTerm2             : String(20);
      BusinessPartnerIsBlocked: Boolean default false;
      CreationDate            : Date;
      CreatedByUser           : String(12);
      LastChangeDate          : Date;
      LastChangedByUser       : String(12);

      to_BusinessPartnerAddress   : Composition of many BusinessPartnerAddresses
                                      on to_BusinessPartnerAddress.BusinessPartner = BusinessPartner;
      to_BusinessPartnerBank      : Composition of many BusinessPartnerBanks
                                      on to_BusinessPartnerBank.BusinessPartner = BusinessPartner;
      to_BusinessPartnerTaxNumber : Composition of many BusinessPartnerTaxNumbers
                                      on to_BusinessPartnerTaxNumber.BusinessPartner = BusinessPartner;
}

entity BusinessPartnerAddresses {
  key BusinessPartner : String(10);
  key AddressID       : String(10);
      StreetName      : String(60);
      HouseNumber     : String(10);
      PostalCode      : String(10);
      CityName        : String(40);
      Country         : String(3);
      Region          : String(3);
      District        : String(40);
}

entity BusinessPartnerBanks {
  key BusinessPartner        : String(10);
  key BankIdentification     : String(4);
      BankCountryKey         : String(3);
      BankNumber             : String(15);
      BankAccount            : String(18);
      BankAccountHolderName  : String(60);
      IBAN                   : String(34); // strongest single fraud/duplicate signal
      IBANValidityStartDate  : Date;
      SWIFTCode              : String(11);
      ValidityStartDate      : Date;
      ValidityEndDate        : Date;
}

entity BusinessPartnerTaxNumbers {
  key BusinessPartner  : String(10);
  key BPTaxType        : String(4);
      BPTaxNumber      : String(20);
      BPTaxLongNumber  : String(60);
}


// =====================================================================
// SECTION 2: Local governance entities — agent-owned, no S/4 equivalent
// Same principle as AutoOrderPolicy / Escalations / PurchaseOrders in
// material-shortage-agent: these exist only in this system and record
// what the agent decided and why, never a projection over a remote entity.
// =====================================================================

entity DuplicateMatchPolicy : cuid, managed {
  policyName          : String(60);
  description         : String(200);
  autoMergeThreshold  : Decimal(5,2);  // match score % at/above which the agent auto-executes
  reviewThreshold     : Decimal(5,2);  // match score % at/above which a candidate is raised for human review at all
  isActive            : Boolean default true;
}

entity DuplicateCandidates : cuid, managed {
  vendorA         : Association to BusinessPartners;
  vendorB         : Association to BusinessPartners;
  matchScore      : Decimal(5,2);
  matchedOn       : String(200);      // e.g. "IBAN, TaxNumber" — which fields drove the score
  status          : String(20) enum { Pending; AutoMerged; PendingApproval; Approved; Rejected };
  llmReasoning    : LargeString;      // drafted comparison briefing — populated only for ambiguous cases
  appliedPolicy   : Association to DuplicateMatchPolicy;
  winner          : Association to BusinessPartners; // record kept
  loser           : Association to BusinessPartners; // record set to obsolete
  detectedAt      : Timestamp;
  resolvedAt      : Timestamp;
  resolvedBy      : String(60);       // 'SYSTEM' for auto-executed, else user ID
}

entity GovernanceLog : cuid {
  candidate     : Association to DuplicateCandidates;
  action        : String(20) enum { Detected; AutoMerged; Escalated; Approved; Rejected };
  actionDetail  : LargeString;        // full reasoning/evidence, so nothing auto-executed is silent
  performedBy   : String(60);         // 'SYSTEM' or user ID
  performedAt   : Timestamp;
}

entity JobRuns : cuid {
  startedAt        : Timestamp;
  completedAt       : Timestamp;
  status            : String(20) enum { Running; Completed; Failed };
  recordsScanned    : Integer;
  candidatesFound   : Integer;
  autoMergedCount   : Integer;
  escalatedCount    : Integer;
  triggeredBy       : String(20);     // 'SCHEDULER' or user ID for a manual run
}
