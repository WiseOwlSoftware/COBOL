      *>--- conformance-case
      *> id: pb9231-occurs-key-is-table-85
      *> rules: [1985-SR-VI.5.8.3-11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.5.8.3 SR11: "The data item identified by data-name-2
      *> must not contain an OCCURS clause except when data-name-2 is
      *> the subject of the entry."
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9231O6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A.
          05 B OCCURS 2 TIMES ASCENDING KEY IS C.
             10 C PIC X OCCURS 2 TIMES.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "X".
           STOP RUN.
