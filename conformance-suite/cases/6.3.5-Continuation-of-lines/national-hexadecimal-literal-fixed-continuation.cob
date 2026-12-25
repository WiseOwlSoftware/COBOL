      *>--- conformance-case
      *> id: national-hexadecimal-literal-fixed-continuation
      *> rules: [SR-6.3.5-p5, 2014-SR-6.3.4-p6, 2002-SR-6.2.4-p6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control:
      *>    national-hexadecimal-literal-fixed-continuation-control
      *> source-format: fixed
      *>---
      *> §2023:6.3.5: "National literals may be continued only with a
      *> floating literal continuation indicator." The literal has the
      *> hexadecimal form, NX, and fills its line through column 72;
      *> the marked line continues it with the fixed indicator.
      *> Fails if the rule is applied to the opening delimiter N alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M12NXF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC N(80) VALUE NX"00410041004100410041004100410041004100410
<<    -    "0410041".
       PROCEDURE DIVISION.
       MAIN-P.
           IF N = N"AAAAAAAAAAAA"
               DISPLAY "CONTINUED"
           END-IF
           STOP RUN.
