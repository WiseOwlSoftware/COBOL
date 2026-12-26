      *>--- conformance-case
      *> id: e85-record-name-qualified
      *> rules: [1985-SR-VII.4.5.3-2, 1985-SR-VII.4.7.3-2,
      *>     1985-SR-VIII.4.6.3-2, 1985-SR-VIII.4.9.3-2,
      *>     1985-SR-IX.4.6.3-2, 1985-SR-IX.4.9.3-2,
      *>    2002-SR-14.8.33.2-2, 2002-SR-14.8.47.2-5,
      *>    2014-SR-14.9.33.2-1, 2014-SR-14.9.47.2-5, SR-14.9.35.3-1,
      *>    SR-14.9.51.3-5, 1985-FMT-VIII.4.4.2, 1985-FMT-IX.4.4.2]
      *> accept: {from: 85}
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §1985:VII.4.7.3 SR2, the same words for the REWRITE of a
      *> sequential file and for both statements of a relative and an
      *> indexed file: "Record-name-1 is the name of a logical record
      *> in the File Section of the Data Division and may be
      *> qualified." Two files of each organization have a record named
      *> R, so each statement needs the qualifier. WRITE goes to both
      *> files of a pair and REWRITE to the second one alone; every
      *> file is read back. A compiler that drops the qualifier writes
      *> to the record of another file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85A17.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S1 ASSIGN TO "E85A17S1.DAT".
           SELECT S2 ASSIGN TO "E85A17S2.DAT".
           SELECT L1 ASSIGN TO "E85A17L1.DAT"
               ORGANIZATION IS RELATIVE.
           SELECT L2 ASSIGN TO "E85A17L2.DAT"
               ORGANIZATION IS RELATIVE.
           SELECT X1 ASSIGN TO "E85A17X1.DAT"
               ORGANIZATION IS INDEXED
               RECORD KEY IS XK1.
           SELECT X2 ASSIGN TO "E85A17X2.DAT"
               ORGANIZATION IS INDEXED
               RECORD KEY IS XK2.
       DATA DIVISION.
       FILE SECTION.
       FD  S1.
       01  R PIC X(5).
       FD  S2.
       01  R PIC X(5).
       FD  L1.
       01  R PIC X(5).
       FD  L2.
       01  R PIC X(5).
       FD  X1.
       01  R.
           05 XK1 PIC X(2).
           05 XV1 PIC X(3).
       FD  X2.
       01  R.
           05 XK2 PIC X(2).
           05 XV2 PIC X(3).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT S1 S2 L1 L2 X1 X2.
           MOVE "S1OLD" TO R OF S1.
           WRITE R OF S1.
           MOVE "S2OLD" TO R OF S2.
           WRITE R OF S2.
           MOVE "L1OLD" TO R OF L1.
           WRITE R OF L1 INVALID KEY DISPLAY "L1 INVALID".
           MOVE "L2OLD" TO R OF L2.
           WRITE R OF L2 INVALID KEY DISPLAY "L2 INVALID".
           MOVE "X1OLD" TO R OF X1.
           WRITE R OF X1 INVALID KEY DISPLAY "X1 INVALID".
           MOVE "X2OLD" TO R OF X2.
           WRITE R OF X2 INVALID KEY DISPLAY "X2 INVALID".
           CLOSE S1 S2 L1 L2 X1 X2.
           OPEN I-O S1 S2 L1 L2 X1 X2.
           PERFORM P2.
           MOVE "S2NEW" TO R OF S2.
           REWRITE R OF S2.
           MOVE "L2NEW" TO R OF L2.
           REWRITE R OF L2.
           MOVE "X2NEW" TO R OF X2.
           REWRITE R OF X2 INVALID KEY DISPLAY "X2 INVALID".
           CLOSE S1 S2 L1 L2 X1 X2.
           OPEN INPUT S1 S2 L1 L2 X1 X2.
           PERFORM P2.
           DISPLAY R OF S1 " " R OF S2.
           DISPLAY R OF L1 " " R OF L2.
           DISPLAY R OF X1 " " R OF X2.
           CLOSE S1 S2 L1 L2 X1 X2.
           STOP RUN.
       P2.
           READ S1 AT END DISPLAY "S1 END".
           READ S2 AT END DISPLAY "S2 END".
           READ L1 AT END DISPLAY "L1 END".
           READ L2 AT END DISPLAY "L2 END".
           READ X1 AT END DISPLAY "X1 END".
           READ X2 AT END DISPLAY "X2 END".
