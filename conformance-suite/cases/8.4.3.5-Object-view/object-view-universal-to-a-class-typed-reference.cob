      *>--- conformance-case
      *> id: object-view-universal-to-a-class-typed-reference
      *> rules: [2002-GR-8.4.2.5.3-7, 2014-GR-8.4.2.5.3-7,
      *>    GR-8.4.3.5.4-7]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the general
      *>    rule gives identifier-1 the description that the syntax
      *>    rules of SET are applied to"}
      *> control: object-view-universal-to-a-class-typed-reference-control
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.5.4 GR7 (§2002:8.4.2.5.3 GR7, §2014:8.4.2.5.3
      *> GR7): "identifier-1 is treated as though it were described as
      *> USAGE OBJECT REFERENCE without any of the optional phrases".
      *> OA is described with a class-name, so SET takes for it only a
      *> reference described with a class-name or ACTIVE-CLASS, SELF or
      *> NULL (§2023:14.9.39.3 SR12). OA2 has the same class as OA, but
      *> its view AS UNIVERSAL has none, so the marked line is refused.
      *> Fails if AS UNIVERSAL changes nothing on a reference of a
      *> class.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OVUNIM.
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
<<         SET OA TO OA2 AS UNIVERSAL
           IF OA = OA2
               DISPLAY "SAME"
           ELSE
               DISPLAY "DIFFERENT"
           END-IF
           STOP RUN.
       END PROGRAM OVUNIM.
       IDENTIFICATION DIVISION.
       CLASS-ID. OVUNIC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS OVUNIC.
