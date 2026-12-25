      *>--- conformance-case
      *> id: object-view-universal-to-a-class-typed-reference-control
      *> rules: [2002-GR-8.4.2.5.3-7, 2014-GR-8.4.2.5.3-7,
      *>    GR-8.4.3.5.4-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> object-view-universal-to-a-class-typed-reference: the same
      *> program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OVUNIM-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS OVUNIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OA USAGE OBJECT REFERENCE OVUNIC.
       01 OA2 USAGE OBJECT REFERENCE OVUNIC.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE OVUNIC "NEW" RETURNING OA2
           SET OA TO OA2
           IF OA = OA2
               DISPLAY "SAME"
           ELSE
               DISPLAY "DIFFERENT"
           END-IF
           STOP RUN.
       END PROGRAM OVUNIM-C.
       IDENTIFICATION DIVISION.
       CLASS-ID. OVUNIC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS OVUNIC.
