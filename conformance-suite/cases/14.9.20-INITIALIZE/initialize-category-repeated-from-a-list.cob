      *>--- conformance-case
      *> id: initialize-category-repeated-from-a-list
      *> rules: [SR-14.9.20.3-6, 2014-SR-14.9.19.2-5,
      *>    2002-SR-14.8.19.2-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: initialize-category-list-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.20.3 SR6 (§2014:14.9.19.2 SR5, §2002:14.8.19.2
      *> SR5): "The same category shall not be repeated in a REPLACING
      *> phrase." NUMERIC is the second of the category names before
      *> the first BY, and it stands before the second BY again. Fails
      *> if the marked statement is accepted in silence, as by a
      *> compiler that compares only the first name of each list.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INICRL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 A1 PIC X(3) VALUE "ABC".
          05 N1 PIC 9(3) VALUE 123.
          05 E1 PIC ZZ9 VALUE "456".
       PROCEDURE DIVISION.
       MAIN-P.
<<         INITIALIZE G
               REPLACING ALPHANUMERIC NUMERIC DATA BY 7
                         NUMERIC DATA BY 9.
           DISPLAY "[" A1 "] [" E1 "]".
           IF N1 = 7 DISPLAY "SEVEN" ELSE DISPLAY "NOT SEVEN".
           STOP RUN.
