      *>--- conformance-case
      *> id: external-in-a-linkage-record
      *> rules: [SR-13.18.22.3-1, 2014-SR-13.18.22.2-1,
      *>    2002-SR-13.16.20.2-1, 1985-SR-X.4.5.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: external-in-a-linkage-record-control
      *> source-format: fixed
      *>---
      *> §2002:13.16.20.2 SR1: "The EXTERNAL clause may be specified
      *> only in file description entries or in record description
      *> entries in the working-storage section." §1985:X.4.5.3 SR1
      *> says the same; §2014:13.18.22.2 SR1 and §2023:13.18.22.3 SR1
      *> name the entries of level 1 in the working-storage section.
      *> The marked entry is a record description entry of the linkage
      *> section. Fails if the clause is refused in the local-storage
      *> section alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M28XL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "M28XLC" USING A.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M28XLC.
       DATA DIVISION.
       LINKAGE SECTION.
<<     01  L-R PIC X(3) EXTERNAL.
       PROCEDURE DIVISION USING L-R.
       SUB-P.
           DISPLAY L-R.
           EXIT PROGRAM.
       END PROGRAM M28XLC.
       END PROGRAM M28XL.
