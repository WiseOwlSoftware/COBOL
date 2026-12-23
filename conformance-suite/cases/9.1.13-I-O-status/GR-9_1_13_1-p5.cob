*>--- conformance-case
*> id: GR-9_1_13_1-p5
*> rules: [GR-9.1.13.1-p5, GR-14.9.10.4-14, GR-14.9.10.4-20, GR-14.9.10.4-21]
*> accept: {from: 2023}
*> requires: [A.3-31]
*> source-format: free
*> portable: unverified
*>---
      *> ISO 9.1.13.1: when the I-O status of a statement raises an EC-I-O exception condition and
      *> checking for it is on, a USE declarative or an exception-checking PERFORM may process it.
      *> "If the statement is a DELETE FILE statement with the ON EXCEPTION phrase specified, then
      *> the only exception processing statements to be executed are those specified within the
      *> ON EXCEPTION phrase." The files are absent, so each DELETE FILE is successful with '05'
      *> (14.9.10.4 GR14), EC-I-O-WARNING.
      *> Legs S, L, R, I (record sequential, line sequential, relative, indexed), both phrases:
      *>   the declarative does not run; the condition is set, so EXCEPTION-STATUS names it; the
      *>   successful statement goes to NOT ON EXCEPTION (GR21 b).
      *> Leg ONLY: ON EXCEPTION alone: no imperative-statement runs and no declarative.
      *> Leg 41: the file is open, the statement is unsuccessful and ON EXCEPTION runs (GR20 c),
      *>   no declarative.
      *> Leg USE: neither phrase: the declarative runs, so the legs above could have run it.
      *> cite.py: OK 9.1.13.1; OK 14.9.10.4 14); OK 14.9.10.4 20); OK 14.9.10.4 21)
       >>TURN EC-I-O EC-I-O-WARNING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DELWARN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FS1 ASSIGN TO "gr91131p5-s.dat" FILE STATUS IS ST.
           SELECT FL1 ASSIGN TO "gr91131p5-l.dat"
               ORGANIZATION IS LINE SEQUENTIAL FILE STATUS IS ST.
           SELECT FR1 ASSIGN TO "gr91131p5-r.dat"
               ORGANIZATION IS RELATIVE FILE STATUS IS ST.
           SELECT FI1 ASSIGN TO "gr91131p5-i.dat"
               ORGANIZATION IS INDEXED RECORD KEY IS I-KEY FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD FS1.
       01 S-REC PIC X(4).
       FD FL1.
       01 L-REC PIC X(4).
       FD FR1.
       01 R-REC PIC X(4).
       FD FI1.
       01 I-REC.
          02 I-KEY PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O.
       D-P.
           DISPLAY "DECLARATIVE " ST.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           DELETE FILE FS1
               ON EXCEPTION DISPLAY "S ON EXCEPTION " ST
               NOT ON EXCEPTION
                   DISPLAY "S NOT " ST " " FUNCTION EXCEPTION-STATUS
           END-DELETE
           DELETE FILE FL1
               ON EXCEPTION DISPLAY "L ON EXCEPTION " ST
               NOT ON EXCEPTION
                   DISPLAY "L NOT " ST " " FUNCTION EXCEPTION-STATUS
           END-DELETE
           DELETE FILE FR1
               ON EXCEPTION DISPLAY "R ON EXCEPTION " ST
               NOT ON EXCEPTION
                   DISPLAY "R NOT " ST " " FUNCTION EXCEPTION-STATUS
           END-DELETE
           DELETE FILE FI1
               ON EXCEPTION DISPLAY "I ON EXCEPTION " ST
               NOT ON EXCEPTION
                   DISPLAY "I NOT " ST " " FUNCTION EXCEPTION-STATUS
           END-DELETE
           DELETE FILE FS1
               ON EXCEPTION DISPLAY "ONLY ON EXCEPTION " ST
           END-DELETE
           DISPLAY "ONLY " ST
           OPEN OUTPUT FS1
           DELETE FILE FS1
               ON EXCEPTION DISPLAY "41 ON EXCEPTION " ST
               NOT ON EXCEPTION DISPLAY "41 NOT " ST
           END-DELETE
           CLOSE FS1
           DELETE FILE FS1
           DELETE FILE FS1
           DISPLAY "USE " ST
           STOP RUN.
