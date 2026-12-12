      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2-occurs-cd-key-is-table
      *> rules: [2002-SR-13.16.36.2-6]
      *> portable: unverified
      *>---
      *> §2002:13.16.36.2 SR6 - the key item shall not contain an OCCURS
      *> clause unless it is the subject of the entry. K1 has OCCURS 2
      *> and is not TB, in a record under an OUTPUT CD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OCCN6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9.
       COMMUNICATION SECTION.
       CD COUT FOR OUTPUT.
       01 REC1.
          05 TB OCCURS 3 ASCENDING KEY IS K1.
             10 K1 PIC 9 OCCURS 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "COMPILED"
           STOP RUN.
      *>--- test
      *> id: g2-occurs-cd-index-in-add
      *> rules: [2002-SR-13.16.36.2-7]
      *> portable: unverified
      *>---
      *> §2002:13.16.36.2 SR7 - index-name-1 appears only as a subscript,
      *> in PERFORM or SEARCH VARYING, in SET or in a relation condition.
      *> ADD 1 TO IX uses the index of a table under an OUTPUT CD as an
      *> identifier, so it is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OCCN7.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9.
       COMMUNICATION SECTION.
       CD COUT FOR OUTPUT.
       01 REC1.
          05 T PIC X OCCURS 3 INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ADD 1 TO IX
           DISPLAY "COMPILED"
           STOP RUN.
      *>--- test
      *> id: g2002u-occ-key-cd-boolean
      *> rules: [2002-SR-13.16.36.2-8]
      *> portable: unverified
      *>---
      *> §2002:13.16.36.2 SR8 - "The KEY phrase shall not be specified
      *> for a data item of class boolean, object, or pointer." K is
      *> PIC 1(4), an elementary boolean item (class boolean), named by
      *> the ASCENDING KEY phrase of a table in a record under an OUTPUT
      *> CD (§2002:A.1.2.2 SR9: such a record redefines the CD's record
      *> area). The compiler must refuse the entry at the KEY phrase;
      *> it fails if the CD record escapes the class check.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OCKB.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  R1.
           05 E OCCURS 3 TIMES ASCENDING KEY IS K.
              10 K PIC 1(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "COMPILED"
           STOP RUN.
      *>--- test
      *> id: g2002u-occ-key-object
      *> rules: [2002-SR-13.16.36.2-8]
      *> portable: unverified
      *>---
      *> §2002:13.16.36.2 SR8 - "The KEY phrase shall not be specified
      *> for a data item of class boolean, object, or pointer." O is
      *> USAGE OBJECT REFERENCE, a universal object reference (class
      *> object), named by the ASCENDING KEY phrase. The table is under a
      *> TYPEDEF STRONG type declaration because §2002:13.16.58.2 SR13
      *> admits this usage only at level 1 or subordinate to a type
      *> declaration with the STRONG phrase, so the KEY rule is the only
      *> one the entry breaks. The compiler must
      *> refuse the entry at the KEY phrase; it fails if the object
      *> leg of the class check is missing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OCKO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T1 TYPEDEF STRONG.
           05 E OCCURS 3 TIMES ASCENDING KEY IS O.
              10 O USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "COMPILED"
           STOP RUN.
      *>--- test
      *> id: g2002u-occ-key-pointer
      *> rules: [2002-SR-13.16.36.2-8]
      *> portable: unverified
      *>---
      *> §2002:13.16.36.2 SR8 - "The KEY phrase shall not be specified
      *> for a data item of class boolean, object, or pointer." P is
      *> USAGE POINTER (class pointer), named by the ASCENDING KEY
      *> phrase. The table is under a TYPEDEF STRONG type declaration
      *> because §2002:13.16.58.2 SR13 admits this usage only at level 1
      *> or subordinate to a type declaration with the STRONG phrase, so
      *> the KEY rule is the only one the entry breaks. The compiler must refuse the entry at the KEY phrase;
      *> it fails if the pointer leg of the class check is missing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OCKP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T1 TYPEDEF STRONG.
           05 E OCCURS 3 TIMES ASCENDING KEY IS P.
              10 P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "COMPILED"
           STOP RUN.
      *>--- test
      *> id: g2-occurs-cd-eight-subscripts
      *> rules: [2002-SR-13.16.36.2-9]
      *> portable: unverified
      *>---
      *> §2002:13.16.36.2 SR9 - nested OCCURS without DEPENDING ON are
      *> allowed while the subscripts required do not exceed seven. A8
      *> needs eight, in a record under an OUTPUT CD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OCCN9.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9.
       COMMUNICATION SECTION.
       CD COUT FOR OUTPUT.
       01 REC1.
          05 A1 OCCURS 2.
           06 A2 OCCURS 2.
            07 A3 OCCURS 2.
             08 A4 OCCURS 2.
              09 A5 OCCURS 2.
               10 A6 OCCURS 2.
                11 A7 OCCURS 2.
                 12 A8 PIC X OCCURS 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "COMPILED"
           STOP RUN.
