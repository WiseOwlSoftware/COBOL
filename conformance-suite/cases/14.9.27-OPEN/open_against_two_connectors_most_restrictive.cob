      *>--- conformance-case
      *> id: open_against_two_connectors_most_restrictive
      *> rules: [2002-GR-14.8.26.3-2, 2014-GR-14.9.26.3-2,
      *>    GR-14.9.27.4-4, 2002-GR-9.1.14-p5, 2014-GR-9.1.14-p5,
      *>    GR-9.1.15-p5, GR-9.1.15-2, 2014-GR-9.1.14-2,
      *>    2002-GR-9.1.14-2]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.4.7]
      *> source-format: fixed
      *>---
      *> §2002:14.8.26.3 GR2, table 20, the head of its columns: "Most
      *> restrictive existing sharing mode and open mode".
      *> §2014:14.9.26.3 GR2 (table 20) and §2023:14.9.27.4 GR4
      *> (table 19) have the same cells. §2002:9.1.14 p5: the sharing
      *> mode and the open mode "shall be allowed by all other file
      *> connectors".
      *> FA is open INPUT, sharing with READ ONLY, and FB INPUT, sharing
      *> with ALL OTHER. FC asks for I-O, sharing with ALL OTHER: FA
      *> does not allow it and FB does. So it is refused, status 61, both
      *> when FA was opened first and when FB was. After CLOSE FA it is
      *> opened, 00. Fails if a request is compared only with the
      *> connector that opened the file last, or first.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OP3CON.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "op3con.dat"
               LOCK MODE IS AUTOMATIC FILE STATUS IS SA.
           SELECT FB ASSIGN TO "op3con.dat"
               LOCK MODE IS AUTOMATIC FILE STATUS IS SB.
           SELECT FC ASSIGN TO "op3con.dat"
               LOCK MODE IS AUTOMATIC FILE STATUS IS SC.
       DATA DIVISION.
       FILE SECTION.
       FD  FA.
       01  RA PIC X(4).
       FD  FB.
       01  RB PIC X(4).
       FD  FC.
       01  RC PIC X(4).
       WORKING-STORAGE SECTION.
       01  SA PIC XX.
       01  SB PIC XX.
       01  SC PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SHARING WITH NO OTHER FA.
           MOVE "DATA" TO RA.
           WRITE RA.
           CLOSE FA.
           OPEN INPUT SHARING WITH READ ONLY FA.
           OPEN INPUT SHARING WITH ALL OTHER FB.
           OPEN I-O SHARING WITH ALL OTHER FC.
           DISPLAY "A FIRST " SA " " SB " " SC.
           CLOSE FA FB.
           OPEN INPUT SHARING WITH ALL OTHER FB.
           OPEN INPUT SHARING WITH READ ONLY FA.
           OPEN I-O SHARING WITH ALL OTHER FC.
           DISPLAY "B FIRST " SB " " SA " " SC.
           CLOSE FA.
           OPEN I-O SHARING WITH ALL OTHER FC.
           DISPLAY "A CLOSED " SC.
           CLOSE FB FC.
           STOP RUN.
