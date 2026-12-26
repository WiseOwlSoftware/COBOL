      *>--- conformance-case
      *> id: pb7029-usage-numeric-pictures-index-items-85
      *> rules: [1985-SR-VI.5.14.3-3, 1985-SR-VI.5.14.3-5, 1985-SR-VI.5.14.3-6,
      *>    1985-SR-VI.5.14.3-7, 1985-SR-VI.5.14.3-2]
      *> accept: [85]
      *> requires: [A.3-15, A.3-23]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.14.3 SR3, an elementary item whose declaration contains, "or ... subordinate to a group
      *> item whose declaration contains, a USAGE clause specifying BINARY, COMPUTATIONAL, or PACKED-DECIMAL
      *> must be declared with a PICTURE character-string that describes a numeric item, i.e., ... only
      *> the symbols 'P', 'S', 'V', and '9'"; SR5, "An index data item can be referenced explicitly only
      *> in a SEARCH or SET statement, a relation condition, the USING phrase of a Procedure Division
      *> header, or the USING phrase of a CALL statement"; SR6, "The BLANK WHEN ZERO, JUSTIFIED, PICTURE,
      *> SYNCHRONIZED, and VALUE clauses must not be specified for data items whose usage is INDEX"; SR7,
      *> an index data item "must not be a conditional variable". Every declaration below is the legal
      *> form: numeric pictures (with S, V and P) under BINARY, COMP and PACKED-DECIMAL, one at group level;
      *> index data items with USAGE INDEX and no PICTURE, BLANK WHEN ZERO, JUSTIFIED, SYNCHRONIZED, VALUE
      *> or condition-name, used only in SET and in relation conditions.
      *> Expected values, from the pictures: US-BIN 12.34 equals 12.34; US-COMP, PIC 99PP, holds 1200
      *> and compares equal to 1200 (P positions are assumed zeros); US-PACK -5.5; UG-A 31 and UG-B 7.5 add
      *> to 38.5, shown through PIC 99.9 as "38.5". Index: TI-A set to 3 goes to the index data item
      *> US-IX1, which goes to TI-B, whose occurrence number is 3 ("TI-B=3"); US-IX1 equals TI-A, and
      *> US-IX2, set from US-IX1, equals US-IX1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USAGEIDX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  POS PIC 9.
       77  TOT PIC 99.9.
       77  US-IX1 USAGE IS INDEX.
       77  US-IX2 INDEX.
       01  US-REC.
           05  US-BIN PIC S9(4)V99 BINARY VALUE 12.34.
           05  US-COMP PIC 99PP COMP.
           05  US-PACK PIC S9(3)V9 USAGE IS PACKED-DECIMAL VALUE -5.5.
           05  US-GRP USAGE IS COMPUTATIONAL.
               10  UG-A PIC S9(4).
               10  UG-B PIC 9(2)V9.
       01  TBL.
           05  TE PIC 9 OCCURS 5 TIMES INDEXED BY TI-A TI-B.
       PROCEDURE DIVISION.
       P1.
           IF US-BIN = 12.34
               DISPLAY "US-BIN OK"
           ELSE
               DISPLAY "US-BIN BAD".
           MOVE 1200 TO US-COMP.
           IF US-COMP = 1200
               DISPLAY "US-COMP OK"
           ELSE
               DISPLAY "US-COMP BAD".
           IF US-PACK = -5.5
               DISPLAY "US-PACK OK"
           ELSE
               DISPLAY "US-PACK BAD".
           MOVE 31 TO UG-A.
           MOVE 7.5 TO UG-B.
           COMPUTE TOT = UG-A + UG-B.
           DISPLAY TOT.
           SET TI-A TO 3.
           SET US-IX1 TO TI-A.
           SET TI-B TO US-IX1.
           SET POS TO TI-B.
           IF POS = 3
               DISPLAY "TI-B=3"
           ELSE
               DISPLAY "TI-B BAD".
           IF US-IX1 = TI-A
               DISPLAY "US-IX1 OK"
           ELSE
               DISPLAY "US-IX1 BAD".
           SET US-IX2 TO US-IX1.
           IF US-IX2 = US-IX1
               DISPLAY "US-IX2 OK"
           ELSE
               DISPLAY "US-IX2 BAD".
           STOP RUN.
