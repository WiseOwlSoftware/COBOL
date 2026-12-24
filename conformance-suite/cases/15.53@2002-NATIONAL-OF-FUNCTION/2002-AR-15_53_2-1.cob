      *>--- conformance-case
      *> id: 2002-AR-15_53_2-1
      *> rules: [2002-AR-15.53.2-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:15.53.2 AR1: "Argument-1 shall be of class alphabetic or
      *> class alphanumeric." A PIC A item and a PIC X item are
      *> converted, and each result is compared with the conversion of
      *> a literal of the same characters. The correspondence of the
      *> characters is the implementor's (§2002:15.53.3 RV1), and the
      *> comparison does not depend on it.
      *> A compiler that refuses an alphabetic argument does not
      *> compile the program. One that converts an item of one of the
      *> classes in another way than the literal displays BAD on its
      *> line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATOF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ALPHA PIC A(3) VALUE "XYZ".
       01 WS-ALNUM PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           IF FUNCTION NATIONAL-OF(WS-ALNUM)
              = FUNCTION NATIONAL-OF("ABC")
               DISPLAY "ALNUM OK"
           ELSE
               DISPLAY "ALNUM BAD"
           END-IF
           IF FUNCTION NATIONAL-OF(WS-ALPHA)
              = FUNCTION NATIONAL-OF("XYZ")
               DISPLAY "ALPHA OK"
           ELSE
               DISPLAY "ALPHA BAD"
           END-IF
           STOP RUN.
