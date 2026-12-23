      *>--- conformance-case
      *> id: pb5658_sd_depending_subscripted
      *> rules: [2002-FMT-13.3.5.1, 2002-SR-13.16.41.2-5,
      *>     2002-GR-13.16.41.3-13, 2002-GR-13.16.41.3-15,
      *>     2002-SR-8.4.1.2.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB5658 - the sort-merge file description entry prints
      *> the RECORD clause's "DEPENDING ON data-name-1".
      *>   cite.py: OK  §2002:13.3.5.1
      *> A data-name-n operand is a "User-defined word, including
      *> qualification and subscription if needed", and the clause's
      *> one rule on the operand refuses no subscript: "Data-name-1
      *> shall describe an elementary unsigned integer in the
      *> working-storage, local-storage, or linkage section."
      *>   cite.py: OK  §2002:5.1.3
      *>   cite.py: OK  §2002:13.16.41.2 SR5
      *> A table element reference shall be subscripted, and each
      *> subscript is an integer literal (docs/conformance, D-CLAUSE-
      *> SUBSCRIPT).
      *>   cite.py: OK  §2002:8.4.1.2.2 SR5
      *> GR13a: at a RELEASE the number of bytes in the record is given
      *> "by the content of the data item referenced by data-name-1".
      *>   cite.py: OK  §2002:13.16.41.3 GR13a
      *> GR15: after a RETURN "the contents of the data item referenced
      *> by data-name-1 will indicate the number of bytes in the record
      *> just read".
      *>   cite.py: OK  §2002:13.16.41.3 GR15
      *>
      *> Derived: the records released are "CXX" (LN (2) = 3) and
      *> "AZZZW" (LN (2) = 5); LN (1) stays 9. Sorted ascending on the
      *> first byte, the first RETURN sets LN (2) to 5 and the second to
      *> 3, so the output is "05 09 AZZZW" then "03 09 CXX". A length
      *> taken from LN (1) would release 8 bytes and return 08.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5658SD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "P5658SD.TMP".
       DATA DIVISION.
       FILE SECTION.
       SD SW RECORD IS VARYING IN SIZE FROM 1 TO 8 CHARACTERS
               DEPENDING ON LN (2).
       01 SW-REC.
          05 SW-K PIC X.
          05 SW-D PIC X(7).
       WORKING-STORAGE SECTION.
       01 LNT.
          05 LN PIC 99 OCCURS 2.
       01 EOF-SW PIC X VALUE "N".
       01  LN-E1 PIC Z9.
       01  LN-E2 PIC Z9.
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       MAIN-P.
           MOVE 9 TO LN (1)
           SORT SW ON ASCENDING KEY SW-K
               INPUT PROCEDURE IS IN-S
               OUTPUT PROCEDURE IS OUT-S
           STOP RUN.
       IN-S SECTION.
       IN-P.
           MOVE 3 TO LN (2)
           MOVE "CXXYYYYY" TO SW-REC
           RELEASE SW-REC
           MOVE 5 TO LN (2)
           MOVE "AZZZWWWW" TO SW-REC
           RELEASE SW-REC.
       OUT-S SECTION.
       OUT-P.
           PERFORM UNTIL EOF-SW = "Y"
               MOVE 0 TO LN (2)
               RETURN SW
                   AT END MOVE "Y" TO EOF-SW
                   NOT AT END
                       MOVE LN (2) TO LN-E1
                       MOVE LN (1) TO LN-E2
                       DISPLAY LN-E1 " " LN-E2 " " SW-REC (1:LN (2))
               END-RETURN
           END-PERFORM.
