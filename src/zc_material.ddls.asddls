@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Material Master - Projection View'
@Metadata.allowExtensions: true
@Search.searchable: true
@ObjectModel.semanticKey: ['MatNumber']
define root view entity ZC_Material
  provider contract transactional_query
  as projection on ZI_Material
{
  key MatUuid,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      MatNumber,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.7
      Description,
      @Search.defaultSearchElement: true
      MatType,
      MatGroup,
      BaseUom,
      IndustrySector,
      Plant,
      StorageLoc,
      PurchasingGroup,
      GrossWeight,
      NetWeight,
      WeightUnit,
      ApprovalStatus,
      ApprovalStatusCriticality,
      CreatedBy,
      CreatedAt,
      LocalLastChangedBy,
      LocalLastChangedAt,
      LastChangedAt
}
