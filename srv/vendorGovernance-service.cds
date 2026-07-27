using {vendorgovernance as db} from '../db/schema';

service VendorGovernanceService {

    entity BusinessPartners          as projection on db.BusinessPartners;

    entity BusinessPartnerAddresses  as projection on db.BusinessPartnerAddresses;

    entity BusinessPartnerBanks      as projection on db.BusinessPartnerBanks;

    entity BusinessPartnerTaxNumbers as projection on db.BusinessPartnerTaxNumbers;

    entity DuplicateMatchPolicy      as projection on db.DuplicateMatchPolicy;

    entity DuplicateCandidates       as projection on db.DuplicateCandidates;

    entity GovernanceLog             as projection on db.GovernanceLog;

    entity JobRuns                   as projection on db.JobRuns;

}
