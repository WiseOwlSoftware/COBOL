      *>--- conformance-case
      *> id: alphabet_of_two_locales_orders_a_table
      *> rules: [DOC-A.4.9-10, 2014-DOC-A.4.8-10, FMT-12.3.7.2,
      *>    2014-FMT-12.3.6.1, GR-12.3.7.4-7, 2014-GR-12.3.6.3-7,
      *>    2002-GR-12.2.6.3-7, 2002-FMT-12.2.6.1, GR-14.6.6-5,
      *>    2014-GR-14.6.6-5, 2002-GR-14.5.6-5]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:A.4.9 item 10: the LOCALE clause and the LOCALE phrases
      *> of the ALPHABET clause. The harness promises that the two
      *> locales put i and I in opposite orders. A table of the two
      *> letters sorted by the alphabet of each locale has the order
      *> LOCALE-COMPARE gives with that locale, and by the alphabet
      *> without a locale-name that of the current locale, L2. The
      *> orders are the locales' and are not shown.
      *> Fails if a form is refused or an alphabet has another order.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALPLOC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL1 FOR ALPHANUMERIC IS LOCALE L1
           ALPHABET AL2 IS LOCALE L2
           ALPHABET ALC IS LOCALE
           ALPHABET AN1 FOR NATIONAL IS LOCALE L1
           ALPHABET AN2 FOR NATIONAL IS LOCALE L2
           LOCALE L1 IS SUITE-LOCALE
           LOCALE L2 IS SUITE-OTHER-LC-COLLATE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 2 TIMES.
       01 N.
          05 M PIC N OCCURS 2 TIMES.
       01 F1 PIC X.
       01 F2 PIC X.
       01 F3 PIC X.
       01 G1 PIC N.
       01 G2 PIC N.
       PROCEDURE DIVISION.
       MAIN-P.
           SET LOCALE LC_COLLATE TO L2
           MOVE "I" TO F1 F2 F3
           MOVE N"I" TO G1 G2
           MOVE "iI" TO T
           MOVE N"i" TO M (1)
           MOVE N"I" TO M (2)
           IF FUNCTION LOCALE-COMPARE (E (1) E (2) L1) = "<"
               MOVE "i" TO F1 END-IF
           IF FUNCTION LOCALE-COMPARE (E (1) E (2) L2) = "<"
               MOVE "i" TO F2 END-IF
           IF FUNCTION LOCALE-COMPARE (E (1) E (2)) = "<"
               MOVE "i" TO F3 END-IF
           IF FUNCTION LOCALE-COMPARE (M (1) M (2) L1) = "<"
               MOVE N"i" TO G1 END-IF
           IF FUNCTION LOCALE-COMPARE (M (1) M (2) L2) = "<"
               MOVE N"i" TO G2 END-IF
           IF F1 NOT = F2 DISPLAY "THE LOCALES DIFFER"
           ELSE DISPLAY "THE LOCALES AGREE" END-IF
           MOVE "iI" TO T
           SORT E ON ASCENDING KEY E COLLATING SEQUENCE IS AL1
           IF E (1) = F1 DISPLAY "AL1 HAS THE ORDER OF L1"
           ELSE DISPLAY "AL1 HAS ANOTHER ORDER" END-IF
           MOVE "iI" TO T
           SORT E ON ASCENDING KEY E COLLATING SEQUENCE IS AL2
           IF E (1) = F2 DISPLAY "AL2 HAS THE ORDER OF L2"
           ELSE DISPLAY "AL2 HAS ANOTHER ORDER" END-IF
           MOVE "iI" TO T
           SORT E ON ASCENDING KEY E COLLATING SEQUENCE IS ALC
           IF E (1) = F3 DISPLAY "ALC HAS THE CURRENT ORDER"
           ELSE DISPLAY "ALC HAS ANOTHER ORDER" END-IF
           MOVE N"i" TO M (1)
           MOVE N"I" TO M (2)
           SORT M ON ASCENDING KEY M
               COLLATING SEQUENCE FOR NATIONAL IS AN1
           IF M (1) = G1
               DISPLAY "AN1 HAS THE ORDER OF L1"
           ELSE DISPLAY "AN1 HAS ANOTHER ORDER" END-IF
           MOVE N"i" TO M (1)
           MOVE N"I" TO M (2)
           SORT M ON ASCENDING KEY M
               COLLATING SEQUENCE FOR NATIONAL IS AN2
           IF M (1) = G2
               DISPLAY "AN2 HAS THE ORDER OF L2"
           ELSE DISPLAY "AN2 HAS ANOTHER ORDER" END-IF
           STOP RUN.
