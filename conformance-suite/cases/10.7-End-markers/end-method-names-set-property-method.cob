      *>--- conformance-case
      *> id: end-method-names-set-property-method
      *> rules: [SR-10.7.3-5, 2014-SR-10.7.2-5, 2002-SR-10.6.2-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: end-method-names-set-property-method-control
      *> source-format: fixed
      *>---
      *> §2023:10.7.3 SR5 (§2014:10.7.2 SR5, §2002:10.6.2 SR5): "If the
      *> PROPERTY phrase is specified in the METHOD-ID paragraph,
      *> method-name-1 shall be omitted." The method has the SET form of
      *> the phrase; the marked end marker gives the property-name.
      *> Fails if only the GET form is known as a property method.
       IDENTIFICATION DIVISION.
       CLASS-ID. ENDSETC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-V PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SET PROPERTY V.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-V PIC 9.
       PROCEDURE DIVISION USING LK-V.
       SMAIN.
           MOVE LK-V TO W-V.
<<     END METHOD V.
       END OBJECT.
       END CLASS ENDSETC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENDSETP.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM ENDSETP.
