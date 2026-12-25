      *>--- conformance-case
      *> id: 2002-GR-14_8_35_3-23
      *> rules: [2002-GR-14.8.35.3-23, 2002-GR-14.8.35.3-18,
      *>    2002-FMT-14.8.35.1]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:14.8.35.3 GR23: "If LC_ALL is specified, the current
      *> locale is saved and a reference to the saved locale is
      *> placed into the pointer data item referenced by
      *> identifier-11." P is null before the statement and not after
      *> it, and a SET LOCALE that takes the saved locale back is
      *> accepted: §2002:14.8.35.3 GR18 raises EC-LOCALE-INVALID-PTR,
      *> a fatal exception, when the pointer does not "reference
      *> saved locale information", as the null pointer Q then does.
      *> A date formatted before and after the return to the saved
      *> locale is the same.
           >>TURN EC-LOCALE-INVALID-PTR CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETLOCS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 Q USAGE POINTER.
       01 D1 PIC X(60) VALUE SPACES.
       01 D2 PIC X(60) VALUE SPACES.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-LOCALE-INVALID-PTR.
       H-P.
           DISPLAY "EC-LOCALE-INVALID-PTR RAISED"
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           SET P Q TO NULL
           IF P = NULL
               DISPLAY "NULL BEFORE"
           END-IF
           MOVE FUNCTION LOCALE-DATE ("20020131") TO D1
           SET P TO LOCALE LC_ALL
           IF P NOT = NULL
               DISPLAY "REFERENCE AFTER"
           END-IF
           SET LOCALE LC_ALL TO SYSTEM-DEFAULT
           SET LOCALE LC_ALL TO P
           MOVE FUNCTION LOCALE-DATE ("20020131") TO D2
           IF D1 = D2
               DISPLAY "SAVED LOCALE BACK"
           END-IF
           SET LOCALE LC_ALL TO Q
           DISPLAY "NULL ACCEPTED"
           STOP RUN.
