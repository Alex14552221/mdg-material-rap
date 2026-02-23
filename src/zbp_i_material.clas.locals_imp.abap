CLASS lhc_material DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR Material RESULT result.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR Material RESULT result.

    " Determinations
    METHODS setMatNumber FOR DETERMINE ON SAVE
      IMPORTING keys FOR Material~setMatNumber.

    METHODS setDefaultStatus FOR DETERMINE ON MODIFY
      IMPORTING keys FOR Material~setDefaultStatus.

    " Validations
    METHODS validateDescription FOR VALIDATE ON SAVE
      IMPORTING keys FOR Material~validateDescription.

    METHODS validateMatType FOR VALIDATE ON SAVE
      IMPORTING keys FOR Material~validateMatType.

    METHODS validateWeights FOR VALIDATE ON SAVE
      IMPORTING keys FOR Material~validateWeights.

    " Actions
    METHODS approveMaterial FOR MODIFY
      IMPORTING keys FOR ACTION Material~approveMaterial RESULT result.

    METHODS rejectMaterial FOR MODIFY
      IMPORTING keys FOR ACTION Material~rejectMaterial RESULT result.

ENDCLASS.

CLASS lhc_material IMPLEMENTATION.

  METHOD get_global_authorizations.
    " No authorization checks for demo purposes
    result = VALUE #( %create      = if_abap_behv=>auth-allowed
                      %update      = if_abap_behv=>auth-allowed
                      %delete      = if_abap_behv=>auth-allowed
                      %action-approveMaterial = if_abap_behv=>auth-allowed
                      %action-rejectMaterial  = if_abap_behv=>auth-allowed ).
  ENDMETHOD.

  METHOD get_instance_features.
    " Read current approval status
    READ ENTITIES OF zi_material IN LOCAL MODE
      ENTITY Material
        FIELDS ( ApprovalStatus )
        WITH CORRESPONDING #( keys )
      RESULT DATA(materials)
      FAILED failed.

    result = VALUE #( FOR material IN materials
      LET is_approved = COND #( WHEN material-ApprovalStatus = 'A'
                                THEN if_abap_behv=>fc-o-disabled
                                ELSE if_abap_behv=>fc-o-enabled )
      IN
      ( %tky                   = material-%tky
        %action-approveMaterial = COND #( WHEN material-ApprovalStatus = 'A'
                                          THEN if_abap_behv=>fc-o-disabled
                                          ELSE if_abap_behv=>fc-o-enabled )
        %action-rejectMaterial  = COND #( WHEN material-ApprovalStatus = 'R'
                                           OR material-ApprovalStatus = 'A'
                                          THEN if_abap_behv=>fc-o-disabled
                                          ELSE if_abap_behv=>fc-o-enabled )
        %update                 = is_approved
        %delete                 = is_approved ) ).
  ENDMETHOD.

  METHOD setMatNumber.
    " Read current data
    READ ENTITIES OF zi_material IN LOCAL MODE
      ENTITY Material
        FIELDS ( MatNumber )
        WITH CORRESPONDING #( keys )
      RESULT DATA(materials).

    " Filter only entries without material number
    DELETE materials WHERE MatNumber IS NOT INITIAL.
    CHECK materials IS NOT INITIAL.

    " Get highest existing material number
    SELECT SINGLE FROM zmat_master
      FIELDS MAX( mat_number )
      INTO @DATA(max_mat_number).

    " Parse number from MAT-XXXXXX format
    DATA(lv_next_number) = 1.
    IF max_mat_number IS NOT INITIAL AND max_mat_number CP 'MAT-*'.
      DATA(lv_num_str) = max_mat_number+4(6).
      lv_next_number = CONV i( lv_num_str ) + 1.
    ENDIF.

    " Also check draft table for highest number
    SELECT SINGLE FROM zmat_master_d
      FIELDS MAX( mat_number )
      INTO @DATA(max_draft_number).

    IF max_draft_number IS NOT INITIAL AND max_draft_number CP 'MAT-*'.
      DATA(lv_draft_num_str) = max_draft_number+4(6).
      DATA(lv_draft_next) = CONV i( lv_draft_num_str ) + 1.
      IF lv_draft_next > lv_next_number.
        lv_next_number = lv_draft_next.
      ENDIF.
    ENDIF.

    " Assign material numbers
    MODIFY ENTITIES OF zi_material IN LOCAL MODE
      ENTITY Material
        UPDATE FIELDS ( MatNumber )
        WITH VALUE #( FOR material IN materials
          INDEX INTO idx
          LET mat_num = |MAT-{ CONV numc6( lv_next_number + idx - 1 ) }|
          IN
          ( %tky      = material-%tky
            MatNumber = mat_num ) )
      REPORTED DATA(update_reported).

    reported = CORRESPONDING #( DEEP update_reported ).
  ENDMETHOD.

  METHOD setDefaultStatus.
    " Read current data
    READ ENTITIES OF zi_material IN LOCAL MODE
      ENTITY Material
        FIELDS ( ApprovalStatus )
        WITH CORRESPONDING #( keys )
      RESULT DATA(materials).

    " Set default status to Draft for new entries
    DELETE materials WHERE ApprovalStatus IS NOT INITIAL.
    CHECK materials IS NOT INITIAL.

    MODIFY ENTITIES OF zi_material IN LOCAL MODE
      ENTITY Material
        UPDATE FIELDS ( ApprovalStatus )
        WITH VALUE #( FOR material IN materials
          ( %tky           = material-%tky
            ApprovalStatus = 'D' ) )
      REPORTED DATA(update_reported).

    reported = CORRESPONDING #( DEEP update_reported ).
  ENDMETHOD.

  METHOD validateDescription.
    " Read current data
    READ ENTITIES OF zi_material IN LOCAL MODE
      ENTITY Material
        FIELDS ( Description )
        WITH CORRESPONDING #( keys )
      RESULT DATA(materials).

    LOOP AT materials INTO DATA(material).
      APPEND VALUE #( %tky = material-%tky ) TO reported-material.

      IF material-Description IS INITIAL.
        APPEND VALUE #( %tky = material-%tky ) TO failed-material.
        APPEND VALUE #( %tky        = material-%tky
                        %state_area = 'VALIDATE_DESCRIPTION'
                        %msg        = new_message_with_text(
                                        severity = if_abap_behv_message=>severity-error
                                        text     = 'Description is required' )
                        %element-Description = if_abap_behv=>mk-on )
          TO reported-material.
      ELSEIF strlen( material-Description ) < 3.
        APPEND VALUE #( %tky = material-%tky ) TO failed-material.
        APPEND VALUE #( %tky        = material-%tky
                        %state_area = 'VALIDATE_DESCRIPTION'
                        %msg        = new_message_with_text(
                                        severity = if_abap_behv_message=>severity-error
                                        text     = 'Description must be at least 3 characters' )
                        %element-Description = if_abap_behv=>mk-on )
          TO reported-material.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD validateMatType.
    " Read current data
    READ ENTITIES OF zi_material IN LOCAL MODE
      ENTITY Material
        FIELDS ( MatType )
        WITH CORRESPONDING #( keys )
      RESULT DATA(materials).

    " Valid material types (SAP standard)
    DATA(valid_types) = VALUE string_table(
      ( `ROH` ) ( `HALB` ) ( `FERT` ) ( `HAWA` ) ( `DIEN` ) ( `NLAG` ) ).

    LOOP AT materials INTO DATA(material).
      APPEND VALUE #( %tky = material-%tky ) TO reported-material.

      IF material-MatType IS NOT INITIAL.
        IF NOT line_exists( valid_types[ table_line = material-MatType ] ).
          APPEND VALUE #( %tky = material-%tky ) TO failed-material.
          APPEND VALUE #( %tky        = material-%tky
                          %state_area = 'VALIDATE_MAT_TYPE'
                          %msg        = new_message_with_text(
                                          severity = if_abap_behv_message=>severity-error
                                          text     = 'Invalid Material Type. Allowed: ROH, HALB, FERT, HAWA, DIEN, NLAG' )
                          %element-MatType = if_abap_behv=>mk-on )
            TO reported-material.
        ENDIF.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD validateWeights.
    " Read current data
    READ ENTITIES OF zi_material IN LOCAL MODE
      ENTITY Material
        FIELDS ( GrossWeight NetWeight )
        WITH CORRESPONDING #( keys )
      RESULT DATA(materials).

    LOOP AT materials INTO DATA(material).
      APPEND VALUE #( %tky = material-%tky ) TO reported-material.

      " Gross weight must be >= net weight (if both provided)
      IF material-GrossWeight IS NOT INITIAL
        AND material-NetWeight IS NOT INITIAL
        AND material-GrossWeight < material-NetWeight.
        APPEND VALUE #( %tky = material-%tky ) TO failed-material.
        APPEND VALUE #( %tky        = material-%tky
                        %state_area = 'VALIDATE_WEIGHTS'
                        %msg        = new_message_with_text(
                                        severity = if_abap_behv_message=>severity-error
                                        text     = 'Gross weight must be greater than or equal to net weight' )
                        %element-GrossWeight = if_abap_behv=>mk-on
                        %element-NetWeight   = if_abap_behv=>mk-on )
          TO reported-material.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD approveMaterial.
    " Set approval status to Approved
    MODIFY ENTITIES OF zi_material IN LOCAL MODE
      ENTITY Material
        UPDATE FIELDS ( ApprovalStatus )
        WITH VALUE #( FOR key IN keys
          ( %tky           = key-%tky
            ApprovalStatus = 'A' ) )
      FAILED failed
      REPORTED reported.

    " Read updated data for result
    READ ENTITIES OF zi_material IN LOCAL MODE
      ENTITY Material
        ALL FIELDS
        WITH CORRESPONDING #( keys )
      RESULT DATA(materials).

    result = VALUE #( FOR material IN materials
      ( %tky   = material-%tky
        %param = material ) ).
  ENDMETHOD.

  METHOD rejectMaterial.
    " Set approval status to Rejected
    MODIFY ENTITIES OF zi_material IN LOCAL MODE
      ENTITY Material
        UPDATE FIELDS ( ApprovalStatus )
        WITH VALUE #( FOR key IN keys
          ( %tky           = key-%tky
            ApprovalStatus = 'R' ) )
      FAILED failed
      REPORTED reported.

    " Read updated data for result
    READ ENTITIES OF zi_material IN LOCAL MODE
      ENTITY Material
        ALL FIELDS
        WITH CORRESPONDING #( keys )
      RESULT DATA(materials).

    result = VALUE #( FOR material IN materials
      ( %tky   = material-%tky
        %param = material ) ).
  ENDMETHOD.

ENDCLASS.
