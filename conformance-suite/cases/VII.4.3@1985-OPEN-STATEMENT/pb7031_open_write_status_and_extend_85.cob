      *>--- conformance-case
      *> id: pb7031_open_write_status_and_extend_85
      *> rules: [1985-GR-VII.4.3.4-23, 1985-GR-VII.4.7.4-6,
      *>     1985-SR-VII.4.3.3-3, 1985-GR-VII.4.3.4-1]
      *> accept: [85, 2002]
      *> requires: [A.3-34]
      *> source-format: fixed
      *>---
      *> §1985:VII.4.3.4 GR23 and §1985:VII.4.7.4 GR6: "The execution
      *> of the OPEN statement causes the value of the I-O status
      *> associated with file-name to be updated" and the same for the
      *> WRITE statement. §1985:VII.4.3.3 SR3: OPEN EXTEND is used only
      *> for files with no LINAGE clause, so F has none. Each operation
      *> of F and of the optional files G and H is followed by the
      *> status it must leave (§1985:VII.1.3.5 GRL2.1, GRL2.2):
      *>   OPEN OUTPUT, WRITE, CLOSE: 00. OPEN EXTEND adds after the last
      *>   record (§1985:VII.4.3.4 GR15): 00. OPEN INPUT 00, READ 00 twice
      *>   (REC1, then REC2 that the extend added), then READ at end 10.
      *>   OPEN INPUT of the optional file G that is not present: 05
      *>   (GRL2.1 c), and the first READ is at end: 10 (GRL2.2 a2).
      *>   OPEN EXTEND of the optional file H that is not present
      *>   creates it (§1985:VII.4.3.4 GR21): 05; WRITE 00, CLOSE 00; it
      *>   then reads back the record written.
      *> Every status read here is a successful one or the at end, none
      *> a critical 3x or 4x.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7031G.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb7031g-f.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS F-ST.
           SELECT OPTIONAL G ASSIGN TO "pb7031g-g.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS G-ST.
           SELECT OPTIONAL H ASSIGN TO "pb7031g-h.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS H-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(4).
       FD  G.
       01  G-REC PIC X(4).
       FD  H.
       01  H-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  F-ST PIC XX.
       01  G-ST PIC XX.
       01  H-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           DISPLAY "OPEN OUTPUT F " F-ST.
           MOVE "REC1" TO F-REC.
           WRITE F-REC.
           DISPLAY "WRITE F       " F-ST.
           CLOSE F.
           DISPLAY "CLOSE F       " F-ST.
           OPEN EXTEND F.
           DISPLAY "OPEN EXTEND F " F-ST.
           MOVE "REC2" TO F-REC.
           WRITE F-REC.
           DISPLAY "WRITE F       " F-ST.
           CLOSE F.
           OPEN INPUT F.
           DISPLAY "OPEN INPUT F  " F-ST.
           READ F AT END DISPLAY "EARLY END " F-ST.
           DISPLAY "READ F        " F-ST " " F-REC.
           READ F AT END DISPLAY "EARLY END " F-ST.
           DISPLAY "READ F        " F-ST " " F-REC.
           READ F AT END DISPLAY "READ F AT END " F-ST.
           CLOSE F.
           OPEN INPUT G.
           DISPLAY "OPEN INPUT G  " G-ST.
           READ G AT END DISPLAY "READ G AT END " G-ST.
           CLOSE G.
           OPEN EXTEND H.
           DISPLAY "OPEN EXTEND H " H-ST.
           MOVE "NEW1" TO H-REC.
           WRITE H-REC.
           DISPLAY "WRITE H       " H-ST.
           CLOSE H.
           OPEN INPUT H.
           DISPLAY "OPEN INPUT H  " H-ST.
           READ H AT END DISPLAY "EARLY END " H-ST.
           DISPLAY "READ H        " H-ST " " H-REC.
           CLOSE H.
           STOP RUN.
