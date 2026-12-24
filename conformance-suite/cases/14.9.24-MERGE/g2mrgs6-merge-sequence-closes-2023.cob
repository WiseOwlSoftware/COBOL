      *>--- conformance-case
      *> id: g2mrgs6-merge-sequence-closes-2023
      *> rules: [GR-14.9.24.4-6, 2014-GR-14.9.23.3-6]
      *> accept: {from: 2014}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:14.9.24.4 GR6 -- USING records out of KEY order: "the
      *> EC-SORT-MERGE-SEQUENCE exception condition is set to exist,
      *> all files associated with the MERGE statement are closed, and
      *> the results of the merge operation are undefined."
      *> Checking is enabled, so the fatal
      *> condition runs the USE procedure; the
      *> procedure ends with RESUME AT NEXT STATEMENT, so it does not
      *> complete normally and control goes to
      *> the end of the MERGE. The MERGE has
      *> GIVING, so the statement that raised the condition is the
      *> MERGE itself. Every file associated with the MERGE (M-A, M-B,
      *> G-OUT) is then closed: a CLOSE of each is attempted for a
      *> file connector not in an open mode, I-O status 42
      *> (§2023:14.9.6.4 GR1), EC-I-O-LOGIC-ERROR, whose USE procedure
      *> also resumes at the next statement. The merged result
      *> (G-OUT's content) is undefined and is not shown.
      *> Leg 2 repeats the MERGE with an OUTPUT PROCEDURE in place of
      *> GIVING: GR6 makes no exception for it, so M-A and M-B are
      *> again closed (42); OUT-C is never reached by RETURN data that
      *> matters (results undefined) and prints nothing.
      *> Derived output, per leg (G = GIVING, O = OUTPUT PROCEDURE):
      *>   SM=EC-SORT-MERGE-SEQUENCE (31-character value, §2023:15.33)
      *>   AFTER-x
      *>   IO=EC-I-O-LOGIC-ERROR / MAS=42
      *>   IO=EC-I-O-LOGIC-ERROR / MBS=42
      *>   (leg G only) IO=EC-I-O-LOGIC-ERROR / GOS=42
      *> A MERGE that raised nothing would print no SM= line; one that
      *> left any of its files open would print 00 for that file and
      *> no IO= line before it.
       >>TURN EC-SORT-MERGE-SEQUENCE EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2MRGS6B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
      *> The sequence is named, so no order rests on the native one.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE.
       SPECIAL-NAMES.
           ALPHABET SUITE-SEQUENCE IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT M-A ASSIGN TO "g2mrgs6xa.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS MAS.
           SELECT M-B ASSIGN TO "g2mrgs6xb.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS MBS.
           SELECT G-OUT ASSIGN TO "g2mrgs6xg.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS GOS.
           SELECT S2 ASSIGN TO "g2mrgs6xs.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  M-A.
       01  A-REC         PIC X(3).
       FD  M-B.
       01  B-REC         PIC X(3).
       FD  G-OUT.
       01  G-REC         PIC X(3).
       SD  S2.
       01  S2-REC        PIC X(3).
       WORKING-STORAGE SECTION.
       01  MAS           PIC XX.
       01  MBS           PIC XX.
       01  GOS           PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SM SECTION.
           USE AFTER EXCEPTION CONDITION EC-SORT-MERGE-SEQUENCE.
       D-SM-P.
           DISPLAY "SM=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       D-IO SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O.
       D-IO-P.
           DISPLAY "IO=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT M-A M-B.
           MOVE "BBB" TO A-REC.
           WRITE A-REC.
           MOVE "AAA" TO A-REC.
           WRITE A-REC.
           MOVE "CCC" TO B-REC.
           WRITE B-REC.
           CLOSE M-A M-B.
           MERGE S2 ON ASCENDING KEY S2-REC
               USING M-A M-B GIVING G-OUT.
           DISPLAY "AFTER-G".
           CLOSE M-A.
           DISPLAY "MAS=" MAS.
           CLOSE M-B.
           DISPLAY "MBS=" MBS.
           CLOSE G-OUT.
           DISPLAY "GOS=" GOS.
           MERGE S2 ON ASCENDING KEY S2-REC
               USING M-A M-B OUTPUT PROCEDURE IS OUT-C.
           DISPLAY "AFTER-O".
           CLOSE M-A.
           DISPLAY "MAS=" MAS.
           CLOSE M-B.
           DISPLAY "MBS=" MBS.
           STOP RUN.
       OUT-C.
           CONTINUE.
