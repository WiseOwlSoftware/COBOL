      *>--- conformance-case
      *> id: 2002-SR-14_8_35_2-23
      *> rules: [2002-SR-14.8.35.2-23, 2002-FMT-14.8.35.1]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:14.8.35.2 SR23: identifier-9 "shall not be a data-pointer
      *> restricted to a type described with the STRONG phrase". P1 and
      *> P2 have no restriction, so they may be moved.
      *> Format 9 (§2002:14.8.35.1) repeats identifier-9,
      *> so one statement moves P1, or P1 and P2: a character up, where
      *> both differ from P0, and down again, where both equal it.
      *> Fails if a data-pointer is refused, or if only the first of
      *> several receivers is moved.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X      PIC X(5) VALUE "HELLO".
       01 P0        USAGE POINTER.
       01 P1        USAGE POINTER.
       01 P2        USAGE POINTER.
       01 B-ITEM    PIC X(5) BASED.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET P0 TO ADDRESS OF WS-X
           SET P1 TO P0
           SET P1 UP BY 1
           IF P1 = P0
               DISPLAY "NOT MOVED"
           ELSE
               DISPLAY "MOVED"
           END-IF
           SET P1 DOWN BY 1
           IF P1 = P0
               DISPLAY "BACK"
           ELSE
               DISPLAY "NOT BACK"
           END-IF
           SET ADDRESS OF B-ITEM TO P1
           DISPLAY B-ITEM
           SET P1 P2 TO P0
           SET P1 P2 UP BY 1
           IF P1 = P2 AND P1 NOT = P0
               DISPLAY "BOTH MOVED"
           ELSE
               DISPLAY "NOT BOTH MOVED"
           END-IF
           SET P1 P2 DOWN BY 1
           IF P1 = P0 AND P2 = P0
               DISPLAY "BOTH BACK"
           ELSE
               DISPLAY "NOT BOTH BACK"
           END-IF
           STOP RUN.
