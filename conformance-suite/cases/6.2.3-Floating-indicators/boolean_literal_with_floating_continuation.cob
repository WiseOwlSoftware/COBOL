      *>--- conformance-case
      *> id: boolean_literal_with_floating_continuation
      *> rules: [SR-6.2.3.2-4, 2014-SR-6.2.2.1-4, 2002-SR-6.1.2.1-4,
      *>    SR-6.3.5-2, 2014-SR-6.3.4-2, 2002-SR-6.2.4-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:6.2.3.2 SR4: "A floating literal continuation indicator
      *> shall be specified only for an alphanumeric, boolean, or
      *> national literal." §2023:6.3.5 item 2: a boolean literal that
      *> ends with the floating indicator is continued. The two parts
      *> make B"10100101".
      *> A compiler that loses the second part has 10100000 in B and
      *> displays the second line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLFLT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 1(8) VALUE B"1010"-
           "0101".
       PROCEDURE DIVISION.
       MAIN-P.
           IF B = B"10100101" DISPLAY "JOINED".
           IF B = B"10100000" DISPLAY "FIRST PART ALONE".
           STOP RUN.
