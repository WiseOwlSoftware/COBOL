      *>--- conformance-case
      *> id: 2002-RV-15_53-p2
      *> rules: [2002-RV-15.53-p2, 2014-RV-15.61-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.53: "The type of the function is national." The
      *> result is compared with a national literal, moved to a
      *> national item and used as the argument of DISPLAY-OF, which
      *> must be of class national (§2002:15.21.2 1); it holds ABC
      *> each time.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATTYPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC N(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION NATIONAL-OF ("ABC") TO WS-N
           IF WS-N = N"ABC"
               DISPLAY "NATIONAL ITEM OK"
           ELSE
               DISPLAY "NATIONAL ITEM WRONG"
           END-IF
           IF FUNCTION NATIONAL-OF ("AB") = N"AB"
               DISPLAY "NATIONAL LITERAL OK"
           ELSE
               DISPLAY "NATIONAL LITERAL WRONG"
           END-IF
           IF FUNCTION DISPLAY-OF (FUNCTION NATIONAL-OF ("ABC")) =
                  "ABC"
               DISPLAY "NATIONAL ARGUMENT OK"
           ELSE
               DISPLAY "NATIONAL ARGUMENT WRONG"
           END-IF
           STOP RUN.
