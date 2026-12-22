      *>--- conformance-case
      *> id: pb6993_assign_using_subscripted
      *> rules: [SR-12.4.5.2-7, GR-12.4.5.3-3, SR-8.4.2.3.3-5,
      *>    2014-FMT-12.4.4.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6984, PB6993 - the ASSIGN clause's USING data-name-1
      *> takes a subscript at every edition that has the phrase.
      *> A data-name-n operand is "User-defined word, including
      *> qualification and subscripting if needed".
      *>   cite.py: OK  §2023:5.2.4
      *>   cite.py: OK  §2002:5.1.3 (the same words, "subscription")
      *> The 2014 and 2023 texts print one rule on the operand, and it
      *> refuses no subscript: "Data-name-1 shall reference an
      *> alphanumeric data item and shall not be subordinate to the file
      *> description entry for file-name-1."
      *>   cite.py: OK  §2023:12.4.5.2 SR7
      *>   cite.py: OK  §2014:12.4.4.2 SR7
      *> At 2002 the rule is "Data-name-1 may be qualified."
      *>   cite.py: OK  §2002:12.3.4.2 SR8
      *> A table element reference shall be subscripted.
      *>   cite.py: OK  §2023:8.4.2.3.3 SR5
      *> The subscripts are integer literals (docs/conformance,
      *> D-CLAUSE-SUBSCRIPT).
      *>
      *> Derived: OUT-F is associated with the content of F-NAME (2),
      *> "P6993A2.DAT", at its OPEN (§2023:12.4.5.3 GR3b). The record
      *> written there is read back through IN-F, assigned USING
      *> IN-NAME, holding "P6993A2.DAT" (the content's meaning is the
      *> implementor's, 12.4.5.3 GR4, so both name it alike): status "00" and the record "SECOND". An
      *> association with F-NAME (1) would have written "P6993A1.DAT",
      *> and the OPEN INPUT of IN-F would then fail with status "35".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6993AU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-F ASSIGN USING F-NAME (2)
               ORGANIZATION IS SEQUENTIAL.
           SELECT IN-F ASSIGN USING IN-NAME
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS IN-FS.
       DATA DIVISION.
       FILE SECTION.
       FD OUT-F.
       01 OUT-R PIC X(6).
       FD IN-F.
       01 IN-R PIC X(6).
       WORKING-STORAGE SECTION.
       01 IN-FS PIC XX.
       01 IN-NAME PIC X(11) VALUE "P6993A2.DAT".
       01 NAMES.
          05 F-NAME PIC X(11) OCCURS 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "P6993A1.DAT" TO F-NAME (1)
           MOVE "P6993A2.DAT" TO F-NAME (2)
           OPEN OUTPUT OUT-F
           MOVE "SECOND" TO OUT-R
           WRITE OUT-R
           CLOSE OUT-F
           OPEN INPUT IN-F
           DISPLAY "OPEN " IN-FS
           IF IN-FS = "00"
               READ IN-F
                   AT END DISPLAY "NO RECORD"
               END-READ
               DISPLAY "READ " IN-FS " " IN-R
               CLOSE IN-F
           END-IF
           STOP RUN.
