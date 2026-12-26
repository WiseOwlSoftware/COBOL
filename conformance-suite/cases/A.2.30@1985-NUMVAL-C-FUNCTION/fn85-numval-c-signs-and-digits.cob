      *>--- conformance-case
      *> id: fn85-numval-c-signs-and-digits
      *> rules: [1989-AR-A.2.30.3-1, 1989-GR-A.2.30.1-p1]
      *> accept: [85]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §1989:A.2.30.3 AR1: the content of argument-1 of NUMVAL-C has
      *> a sign + or - before the currency string, or +, -, CR or DB
      *> after the digits; the digits may end with a decimal point, or
      *> begin with one; the currency string may be left out, as in
      *> the last two forms. "digit is a string of one or more digits",
      *> so the strings between the commas may have any length, as in
      *> 1,23,4. Each value is that of its digits with its sign
      *> (§1989:A.2.30.4 RV1). Fails if a form is refused, or read with
      *> another sign or value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85AF03.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-FORMS.
           02  FILLER PIC X(8) VALUE "+ $5".
           02  FILLER PIC X(8) VALUE "-$ 6".
           02  FILLER PIC X(8) VALUE " $3 -".
           02  FILLER PIC X(8) VALUE "$4+".
           02  FILLER PIC X(8) VALUE "$7DB".
           02  FILLER PIC X(8) VALUE "$1,234CR".
           02  FILLER PIC X(8) VALUE "$12.".
           02  FILLER PIC X(8) VALUE "$.5".
           02  FILLER PIC X(8) VALUE "1,234".
           02  FILLER PIC X(8) VALUE "1,23,4".
       01  WS-LIST REDEFINES WS-FORMS.
           02  WS-FORM PIC X(8) OCCURS 10.
       01  WS-I        PIC 99.
       01  WS-VALUE    PIC +9999.9.
       PROCEDURE DIVISION.
       P-1.
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 10
               COMPUTE WS-VALUE =
                   FUNCTION NUMVAL-C (WS-FORM (WS-I))
               DISPLAY "[" WS-FORM (WS-I) "] " WS-VALUE
           END-PERFORM
           STOP RUN.
