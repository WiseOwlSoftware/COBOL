      *>--- conformance-case
      *> id: pb6488-s3-evaluate-range-mixed-class-2002
      *> rules: [2002-SR-14.8.12.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> PB6488 S3: the 2002 counterpart of g2evr04_range_mixed_class_refused, the same program. At --std 2002 the message cites this
      *> edition's own clause (checked with cite.py --check in §2002), never the §2023 one.
      *> §2002:14.8.12.2 SR4 - "The two operands in a range-expression
      *> shall be of the same class and shall not be of class boolean,
      *> object or pointer."
      *>   cite.py --check "§2002:14.8.12.2 SR4" "The two operands in a
      *>   range-expression shall be of the same class and shall not be
      *>   of class boolean, object or pointer" -> OK
      *> Leg: SAME CLASS. WS-LO is PIC N(2), class national; WS-HI is
      *> PIC X(2), class alphanumeric: two classes in one range.
      *> Every other line is legal 2002 source, so the one diagnosis is
      *> SR4 at the WHEN line; g2evr00_range_same_class_accepted is the
      *> same shape with legal operands and runs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6488S3X02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-S  PIC X(2) VALUE "BB".
       01 WS-LO PIC N(2) VALUE N"AA".
       01 WS-HI PIC X(2) VALUE "ZZ".
       PROCEDURE DIVISION.
       MAIN-P.
           EVALUATE WS-S
               WHEN WS-LO THRU WS-HI
                   DISPLAY "IN"
               WHEN OTHER
                   DISPLAY "OUT"
           END-EVALUATE.
           STOP RUN.
