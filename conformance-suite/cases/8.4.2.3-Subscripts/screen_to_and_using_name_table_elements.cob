      *>--- conformance-case
      *> id: screen_to_and_using_name_table_elements
      *> rules: [SR-8.4.2.3.3-5, 2014-SR-8.4.1.2.2-5,
      *>    2002-SR-8.4.1.2.2-5]
      *> accept: {from: 2002}
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2023:8.4.2.3.3 SR5 (§2014:8.4.1.2.2 SR5, and §2002:8.4.1.2.2
      *> SR5, where the item is e): "Each table element reference shall be
      *> subscripted except when such reference appears: ... f) In the
      *> FROM, TO, or USING clause of a screen description entry when
      *> the subject of the entry has an OCCURS clause."
      *> TF, TT and TU are table elements, and the screen entries name
      *> them without a subscript. The screen is not displayed.
      *> Fails if one of the three references is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCRTAB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TABS.
           05  TF PIC 9(2) OCCURS 3 TIMES.
           05  TT PIC 9(2) OCCURS 3 TIMES.
           05  TU PIC 9(2) OCCURS 3 TIMES.
       SCREEN SECTION.
       01  S1.
           05  LINE 1 COLUMN 1 VALUE " ".
           05  OCCURS 3 TIMES COLUMN PLUS 1 PIC 9(2) FROM TF.
           05  OCCURS 3 TIMES COLUMN PLUS 1 PIC 9(2) TO TT.
           05  OCCURS 3 TIMES COLUMN PLUS 1 PIC 9(2) USING TU.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "ACCEPTED"
           STOP RUN.
