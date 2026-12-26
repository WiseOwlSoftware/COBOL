*>--- conformance-case
*> id: pb1402_basic_letters_case_2002
*> rules: [2002-GR-8.1.2.1-1, 2002-GR-8.1.2.1-3, 2014-GR-8.1.2-p2,
*>    2014-GR-8.1.2-T2.1, 2014-GR-8.1.2.1-3, 2002-GR-8.1.2-T2.1]
*> accept: [2002, 2014]
*> requires: [A.3-22]
*> source-format: free
*>---
      *> §2002:8.1.2.1 GR1 - the implementor maps the COBOL character repertoire to coded character
      *> sets, whatever the mapping: a program written in basic letters, digits and special
      *> characters is accepted under it.
      *> §2002:8.1.2.1 GR3a - "each uppercase COBOL basic letter is equivalent to its corresponding
      *> lowercase COBOL basic letter": every user-defined word below is declared in one case and
      *> referred to in another or in mixed case (data-, condition-, paragraph- and program-names
      *> and a linkage parameter), so each reference finds its declaration.
      *> (Extended letters are in pb1402_extended_letters: which exist is the implementor's,
      *> GR4a.) Expected: the counter reaches 7 (ZAEHLER  7), the alphanumeric item shows CREME,
      *> ITEM-A R, and the called program shows the argument. The literal 1.5e+1 has a small letter
      *> as its exponent symbol: it is 15 (FIFTEEN).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1402BL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ZAEHLER         PIC 9(2) VALUE 0.
          88 UEBER-FUENF  VALUE 6 THRU 99.
       01 ZAEHLER-E       PIC Z9.
       01 CAFE            PIC X(5) VALUE "CREME".
       01 ITEM-A          PIC X    VALUE "R".
       01 F-L             usage float-long value 1.5e+1.
       PROCEDURE DIVISION.
       ANFANG.
           PERFORM Schritt-E 7 TIMES.
           MOVE zaehler TO Zaehler-e.
           IF ueber-fuenf DISPLAY "ZAEHLER " zaehler-e END-IF.
           DISPLAY cafe.
           DISPLAY item-A.
           if f-l = 15 display "FIFTEEN" end-if.
           CALL "PRUEFUNG" USING Cafe.
           STOP RUN.
       schritt-e.
           ADD 1 TO Zaehler.
       END PROGRAM pb1402bl.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRUEFUNG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 TEXT-E PIC X(5).
       PROCEDURE DIVISION USING text-e.
           DISPLAY "PRUEFUNG " Text-E.
           GOBACK.
       END PROGRAM Pruefung.
