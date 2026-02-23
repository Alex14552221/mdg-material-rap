CLASS zcl_mat_generate_data DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.

CLASS zcl_mat_generate_data IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.

    " Delete existing test data
    DELETE FROM zmat_master.

    " Insert 6 sample materials
    INSERT zmat_master FROM TABLE @( VALUE #(
      ( client           = sy-mandt
        mat_uuid         = cl_system_uuid=>create_uuid_x16_static( )
        mat_number       = 'MAT-000001'
        description      = 'Steel Plate 10mm Hot-Rolled'
        mat_type         = 'ROH'
        mat_group        = '001'
        base_uom         = 'KG'
        industry_sector  = 'M'
        plant            = '1000'
        storage_loc      = '0001'
        purchasing_group = '001'
        gross_weight     = '12.500'
        net_weight       = '10.000'
        weight_unit      = 'KG'
        approval_status  = 'A'
        created_by       = sy-uname
        created_at       = cl_abap_context_info=>get_system_time( )
        local_last_changed_by = sy-uname
        local_last_changed_at = cl_abap_context_info=>get_system_time( )
        last_changed_at  = cl_abap_context_info=>get_system_time( ) )

      ( client           = sy-mandt
        mat_uuid         = cl_system_uuid=>create_uuid_x16_static( )
        mat_number       = 'MAT-000002'
        description      = 'Aluminum Profile T-Slot 40x40'
        mat_type         = 'HALB'
        mat_group        = '002'
        base_uom         = 'M'
        industry_sector  = 'M'
        plant            = '1000'
        storage_loc      = '0001'
        purchasing_group = '001'
        gross_weight     = '2.400'
        net_weight       = '2.200'
        weight_unit      = 'KG'
        approval_status  = 'A'
        created_by       = sy-uname
        created_at       = cl_abap_context_info=>get_system_time( )
        local_last_changed_by = sy-uname
        local_last_changed_at = cl_abap_context_info=>get_system_time( )
        last_changed_at  = cl_abap_context_info=>get_system_time( ) )

      ( client           = sy-mandt
        mat_uuid         = cl_system_uuid=>create_uuid_x16_static( )
        mat_number       = 'MAT-000003'
        description      = 'Electric Motor 5.5kW IE3'
        mat_type         = 'FERT'
        mat_group        = '003'
        base_uom         = 'ST'
        industry_sector  = 'M'
        plant            = '1100'
        storage_loc      = '0001'
        purchasing_group = '002'
        gross_weight     = '45.000'
        net_weight       = '38.500'
        weight_unit      = 'KG'
        approval_status  = 'D'
        created_by       = sy-uname
        created_at       = cl_abap_context_info=>get_system_time( )
        local_last_changed_by = sy-uname
        local_last_changed_at = cl_abap_context_info=>get_system_time( )
        last_changed_at  = cl_abap_context_info=>get_system_time( ) )

      ( client           = sy-mandt
        mat_uuid         = cl_system_uuid=>create_uuid_x16_static( )
        mat_number       = 'MAT-000004'
        description      = 'Industrial Lubricant ISO VG 68'
        mat_type         = 'NLAG'
        mat_group        = '004'
        base_uom         = 'L'
        industry_sector  = 'C'
        plant            = '1200'
        storage_loc      = '0002'
        purchasing_group = '003'
        gross_weight     = '1.050'
        net_weight       = '0.920'
        weight_unit      = 'KG'
        approval_status  = 'A'
        created_by       = sy-uname
        created_at       = cl_abap_context_info=>get_system_time( )
        local_last_changed_by = sy-uname
        local_last_changed_at = cl_abap_context_info=>get_system_time( )
        last_changed_at  = cl_abap_context_info=>get_system_time( ) )

      ( client           = sy-mandt
        mat_uuid         = cl_system_uuid=>create_uuid_x16_static( )
        mat_number       = 'MAT-000005'
        description      = 'Consulting Service SAP S/4HANA'
        mat_type         = 'DIEN'
        mat_group        = '005'
        base_uom         = 'ST'
        industry_sector  = 'M'
        plant            = '1000'
        storage_loc      = ''
        purchasing_group = '001'
        gross_weight     = '0.000'
        net_weight       = '0.000'
        weight_unit      = ''
        approval_status  = 'D'
        created_by       = sy-uname
        created_at       = cl_abap_context_info=>get_system_time( )
        local_last_changed_by = sy-uname
        local_last_changed_at = cl_abap_context_info=>get_system_time( )
        last_changed_at  = cl_abap_context_info=>get_system_time( ) )

      ( client           = sy-mandt
        mat_uuid         = cl_system_uuid=>create_uuid_x16_static( )
        mat_number       = 'MAT-000006'
        description      = 'Office Chair Ergonomic Premium'
        mat_type         = 'HAWA'
        mat_group        = '006'
        base_uom         = 'ST'
        industry_sector  = 'M'
        plant            = '1100'
        storage_loc      = '0001'
        purchasing_group = '002'
        gross_weight     = '18.000'
        net_weight       = '15.500'
        weight_unit      = 'KG'
        approval_status  = 'R'
        created_by       = sy-uname
        created_at       = cl_abap_context_info=>get_system_time( )
        local_last_changed_by = sy-uname
        local_last_changed_at = cl_abap_context_info=>get_system_time( )
        last_changed_at  = cl_abap_context_info=>get_system_time( ) )
    ) ).

    out->write( |6 sample materials created successfully.| ).
    out->write( |MAT-000001: Steel Plate (ROH, Approved)| ).
    out->write( |MAT-000002: Aluminum Profile (HALB, Approved)| ).
    out->write( |MAT-000003: Electric Motor (FERT, Draft)| ).
    out->write( |MAT-000004: Industrial Lubricant (NLAG, Approved)| ).
    out->write( |MAT-000005: Consulting Service (DIEN, Draft)| ).
    out->write( |MAT-000006: Office Chair (HAWA, Rejected)| ).

  ENDMETHOD.

ENDCLASS.
