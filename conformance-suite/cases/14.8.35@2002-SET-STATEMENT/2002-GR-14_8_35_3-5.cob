      *>--- conformance-case
      *> id: 2002-GR-14_8_35_3-5
      *> rules: [2002-GR-14.8.35.3-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.35.3 GR5: with TRUE, "the literal in the VALUE
      *> clause associated with condition-name-1 is placed in the
      *> conditional variable according to the rules for the VALUE
      *> clause". The short literal "A" is left-justified and space
      *> filled, ALL literals repeat to the item's length
      *> (alphanumeric, national and boolean), and a numeric item
      *> gets the number. For a group with a table "its length is
      *> determined as specified in 13.16.36, OCCURS clause": with
      *> three occurrences the group holds ABA. "If more than one
      *> literal is specified in the VALUE clause, the conditional
      *> variable is set to the value of the first literal": M gets
      *> 7, not 3 or 5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETTRUE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X-1 PIC X(3) VALUE "ZZZ".
          88 X-SHORT VALUE "A".
          88 X-ALL VALUE ALL "PQ".
       01 N-1 PIC N(5) VALUE N"ZZZZZ".
          88 N-ALL VALUE ALL N"AB".
       01 B-1 PIC 1(5) VALUE B"11111".
          88 B-ALL VALUE ALL B"10".
       01 M PIC 9(2) VALUE 99.
          88 M-ODD VALUE 7 3 5.
       01 M-E PIC Z9.
       01 K PIC 9 VALUE 3.
       01 G.
          88 G-ALL VALUE ALL "AB".
          05 G-T PIC X OCCURS 1 TO 5 TIMES DEPENDING ON K.
       PROCEDURE DIVISION.
       MAIN-P.
           SET X-SHORT TO TRUE
           DISPLAY "SHORT [" X-1 "]"
           SET X-ALL TO TRUE
           DISPLAY "ALL [" X-1 "]"
           SET N-ALL TO TRUE
           IF N-1 = N"ABABA"
               DISPLAY "NATIONAL ABABA"
           ELSE
               DISPLAY "NATIONAL WRONG"
           END-IF
           SET B-ALL TO TRUE
           IF B-1 = B"10101"
               DISPLAY "BOOLEAN 10101"
           ELSE
               DISPLAY "BOOLEAN WRONG"
           END-IF
           SET M-ODD TO TRUE
           MOVE M TO M-E
           DISPLAY "FIRST" M-E
           SET G-ALL TO TRUE
           DISPLAY "GROUP [" G "]"
           STOP RUN.
