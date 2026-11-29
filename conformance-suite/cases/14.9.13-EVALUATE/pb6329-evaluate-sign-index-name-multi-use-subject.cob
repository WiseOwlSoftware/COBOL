*>--- conformance-case
*> id: pb6329-evaluate-sign-index-name-multi-use-subject
*> rules: [SR-14.9.13.3-8, SR-8.8.4.7.3-1]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB6329 review R1-1, the multi-use twin of pb6329-evaluate-sign-index-name-subject: two sign arms make the subject a
      *> 14.9.13.4 GR3 intermediate, and the screen must still judge the index-name as written.
      *> `EVALUATE IX WHEN POSITIVE` is `IX IS POSITIVE` (14.9.13.3 SR8), whose operand is an arithmetic expression
      *> (8.8.4.7.3 SR1). An index-name may be specified only as a subscript, in the VARYING phrase of a PERFORM or
      *> SEARCH, in SET, or as an operand in a relation condition (13.18.38.3 SR7), none an arithmetic expression,
      *> so the written sign condition is refused (COBOL1637) and the partial form compiled clean.
      *>   cite.py --check "§2023:13.18.38.3 SR7" "Index-name-1 may be specified only in the following contexts" -> OK
      *>   cite.py --check "§2023:14.9.13.3 SR8" "that selection object is treated as though it were specified as condition-2" -> OK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6329IM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ELT PIC X OCCURS 5 INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN.
           SET IX TO 2
           EVALUATE IX
              WHEN POSITIVE DISPLAY "P"
              WHEN NEGATIVE DISPLAY "N"
              WHEN OTHER DISPLAY "OTHER"
           END-EVALUATE
           STOP RUN.
