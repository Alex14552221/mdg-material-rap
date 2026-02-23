@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Material Master - Interface View'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
  serviceQuality: #X,
  sizeCategory: #S,
  dataClass: #MIXED
}
define root view entity ZI_Material
  as select from zmat_master
{
  key mat_uuid              as MatUuid,
      mat_number            as MatNumber,
      description           as Description,
      mat_type              as MatType,
      mat_group             as MatGroup,
      base_uom              as BaseUom,
      industry_sector       as IndustrySector,
      plant                 as Plant,
      storage_loc           as StorageLoc,
      purchasing_group      as PurchasingGroup,
      @Semantics.quantity.unitOfMeasure: 'WeightUnit'
      gross_weight          as GrossWeight,
      @Semantics.quantity.unitOfMeasure: 'WeightUnit'
      net_weight            as NetWeight,
      weight_unit           as WeightUnit,
      approval_status       as ApprovalStatus,

      case approval_status
        when 'A' then 3  -- Green (Positive)
        when 'R' then 1  -- Red (Negative)
        when 'D' then 2  -- Yellow (Critical/Warning)
        else 0            -- Grey (None)
      end                         as ApprovalStatusCriticality,

      @Semantics.user.createdBy: true
      created_by            as CreatedBy,
      @Semantics.systemDateTime.createdAt: true
      created_at            as CreatedAt,
      @Semantics.user.localInstanceLastChangedBy: true
      local_last_changed_by as LocalLastChangedBy,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at as LocalLastChangedAt,
      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at       as LastChangedAt
}
