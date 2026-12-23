      *>--- conformance-case
      *> id: pb8240_long_all_literal_2002
      *> rules: [GR-8.3.3.6.4-2, GR-14.9.20.4-6,
      *>    2002-GR-8.3.1.2.5.3-2, 2014-GR-8.3.1.2.5.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8240. The figurative constant ALL literal
      *> repeated to 8,400,000 character positions (§2023:8.3.3.6.4
      *> GR2) where COBOL-2002 adds a place for it: the VALUE
      *> clause of a national and of a boolean item, of a based
      *> item that ALLOCATE INITIALIZED gives its value, and with a
      *> constant-name as the literal; the table format of the
      *> VALUE clause, with a value for a part of the occurrences;
      *> INITIALIZE ALL TO VALUE and INITIALIZE REPLACING; SET
      *> condition-name TO FALSE; and the WHEN phrase of EVALUATE.
      *> Position p holds character ((p - 1) mod n) + 1 of an
      *> n-character literal: 8,400,000 and 4,200,000 are even and
      *> multiples of 3, so a literal of two or three characters
      *> ends whole at the last position.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P8240B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C-TEXT CONSTANT AS "QZ".
       01 W-NATIONAL PIC N(8400000) VALUE ALL N"AB".
       01 W-BOOLEAN PIC 1(8400000) VALUE ALL B"10".
       01 W-CONSTANT-NAME PIC X(8400000) VALUE ALL C-TEXT.
       01 W-BASED PIC X(8400000) BASED VALUE ALL "BD".
       01 W-TABLE.
          05 W-T PIC X(4200000) OCCURS 3 TIMES
             VALUES ALL "TU" FROM (1) TO (2)
                    ALL "VWX" FROM (3).
       01 W-INIT PIC X(8400000) VALUE ALL "IJ".
          88 IS-SHORT VALUE "SHORT" FALSE ALL "NO".
       PROCEDURE DIVISION.
       MAIN-P.
           IF W-NATIONAL (8399999:2) = N"AB"
               DISPLAY "NATIONAL"
           END-IF.
           DISPLAY "BOOLEAN " W-BOOLEAN (8399999:2).
           DISPLAY "CONSTANT-NAME " W-CONSTANT-NAME (8399999:2).
           ALLOCATE W-BASED INITIALIZED.
           DISPLAY "BASED " W-BASED (8399999:2).
           DISPLAY "TABLE " W-T (2) (4199999:2) " "
               W-T (3) (4199998:3).
           MOVE SPACES TO W-INIT.
           INITIALIZE W-INIT ALL TO VALUE.
           DISPLAY "TO VALUE " W-INIT (8399999:2).
           INITIALIZE W-INIT REPLACING ALPHANUMERIC DATA BY ALL "KL".
           DISPLAY "REPLACING " W-INIT (8399999:2).
           EVALUATE W-INIT
               WHEN ALL "KM" DISPLAY "WRONG"
               WHEN ALL "KL" DISPLAY "EVALUATE"
           END-EVALUATE.
           SET IS-SHORT TO FALSE.
           DISPLAY "FALSE " W-INIT (8399999:2).
           STOP RUN.
