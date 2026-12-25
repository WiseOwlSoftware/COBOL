      *>--- conformance-case
      *> id: 1985-GR-III_2-p74
      *> rules: [1985-GR-III.2-p74, 1985-GR-VI.6.19.4-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:III.2 p74: "The logical removal of all editing
      *> characters from a numeric edited data item in order to
      *> determine that item's unedited numeric value." The items here
      *> hold each editing character: B 0 + - CR DB Z * $ , . and /.
      *> Each is moved to a numeric item, which then has the value that
      *> was edited (§1985:VI.6.19.4 GR4).
      *> Fails if an inserted 0 is taken for a digit of the value, or
      *> if a sign, an asterisk or a floating symbol is not removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEEDIT.
      * III.2 p74: de-edit - the editing characters of a numeric edited
      * item are removed to obtain its unedited numeric value.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E1              PIC $Z,ZZ9.99CR.
       01  E2              PIC 99B99/990.
       01  E3              PIC ***9.99-.
       01  E4              PIC +++9.99.
       01  E5              PIC $$$9.99DB.
       01  N               PIC S9(4)V99.
       01  N2              PIC 9(6).
       PROCEDURE DIVISION.
       P1.
           MOVE -1234.56 TO E1.
           MOVE E1 TO N.
           IF N = -1234.56 DISPLAY "DE=OK" ELSE DISPLAY "DE=BAD".
           MOVE 123456 TO E2.
           MOVE E2 TO N2.
           IF N2 = 123456 DISPLAY "B 0 /" ELSE DISPLAY "E2 BAD".
           MOVE -5.25 TO E3.
           MOVE E3 TO N.
           IF N = -5.25 DISPLAY "* -" ELSE DISPLAY "E3 BAD".
           MOVE 41.5 TO E4.
           MOVE E4 TO N.
           IF N = 41.5 DISPLAY "+" ELSE DISPLAY "E4 BAD".
           MOVE -7.5 TO E5.
           MOVE E5 TO N.
           IF N = -7.5 DISPLAY "$ DB" ELSE DISPLAY "E5 BAD".
           STOP RUN.
