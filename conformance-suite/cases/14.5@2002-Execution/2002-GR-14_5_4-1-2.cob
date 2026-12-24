      *>--- conformance-case
      *> id: 2002-GR-14_5_4-1-2
      *> rules: [2002-GR-14.5.4-1, 2014-GR-14.6.4-1]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.8]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.4 p1: locale identification precedes function
      *> evaluation, so a locale switch made while the function's
      *> argument is evaluated does not apply to that function.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. SWLOC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE GER IS "de-DE".
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(8).
       PROCEDURE DIVISION RETURNING R.
           SET LOCALE LC_TIME TO GER
           MOVE "20021231" TO R
           GOBACK.
       END FUNCTION SWLOC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCSTEP1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE GER IS "de-DE".
       REPOSITORY.
           FUNCTION SWLOC
           FUNCTION ALL INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ROOTD PIC X(40).
       01 GERD  PIC X(40).
       01 GOT   PIC X(40).
       PROCEDURE DIVISION.
           MOVE FUNCTION LOCALE-DATE("20021231") TO ROOTD
           MOVE FUNCTION LOCALE-DATE("20021231" GER) TO GERD
           MOVE FUNCTION LOCALE-DATE(FUNCTION SWLOC) TO GOT
           IF ROOTD = GERD
               DISPLAY "FORMATS SAME"
           ELSE
               DISPLAY "FORMATS DIFFER"
           END-IF
           IF GOT = ROOTD
               DISPLAY "LOCALE IDENTIFIED BEFORE FUNCTION"
           ELSE
               DISPLAY "LOCALE IDENTIFIED AFTER FUNCTION"
           END-IF
           IF FUNCTION LOCALE-DATE("20021231") = GERD
               DISPLAY "SWITCH TOOK EFFECT"
           ELSE
               DISPLAY "NO SWITCH"
           END-IF
           STOP RUN.
       END PROGRAM LOCSTEP1.
