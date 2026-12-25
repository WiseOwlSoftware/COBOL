      *>--- conformance-case
      *> id: suite14_size_error_phrases
      *> rules: [GR-14.7.5-p1, GR-14.7.5-p6, GR-14.7.5-L2.3,
      *>    2014-GR-14.7.4-3, 2014-GR-14.9.11.3-6, GR-14.7.5-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The SIZE ERROR phrase enables the check for the size error
      *> condition (§2014:14.7.4, §2023:14.7.5). When the condition
      *> exists, the receiving item keeps its value, the phrase is
      *> executed and control goes to the end of the statement; NOT ON
      *> SIZE ERROR is not executed. When it does not exist, only NOT ON
      *> SIZE ERROR is.
      *> 9 + 1 does not fit PIC 9; 5 + 1 does. The quotient 59 / 3 = 19
      *> does not fit PIC 9, so the quotient and the remainder both keep
      *> their values (§2014:14.9.11.3 GR6).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14SZEP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X   PIC 9 VALUE 9.
       01  Q   PIC 9 VALUE 7.
       01  R   PIC 9 VALUE 4.
       01  F   PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "---" TO F.
           ADD 1 TO X ON SIZE ERROR MOVE "ERR" TO F
               NOT ON SIZE ERROR MOVE "NOT" TO F
           END-ADD.
           IF X = 9 DISPLAY "ADD1 KEPT " F
               ELSE DISPLAY "ADD1 CHANGED " F END-IF.
           MOVE 5 TO X.
           ADD 1 TO X ON SIZE ERROR MOVE "ERR" TO F
               NOT ON SIZE ERROR MOVE "NOT" TO F
           END-ADD.
           IF X = 6 DISPLAY "ADD2 SIX " F
               ELSE DISPLAY "ADD2 WRONG " F END-IF.
           DIVIDE 59 BY 3 GIVING Q REMAINDER R
               ON SIZE ERROR MOVE "ERR" TO F
               NOT ON SIZE ERROR MOVE "NOT" TO F
           END-DIVIDE.
           IF Q = 7 AND R = 4 DISPLAY "DIV KEPT " F
               ELSE DISPLAY "DIV CHANGED " F END-IF.
           STOP RUN.
