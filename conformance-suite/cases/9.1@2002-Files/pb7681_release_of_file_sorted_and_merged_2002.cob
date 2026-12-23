      *>--- conformance-case
      *> id: pb7681_release_of_file_sorted_and_merged_2002
      *> rules: [2002-SR-9.1.17-p2, 2002-GR-9.1.16-p1,
      *>    2014-SR-9.1.17-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7681, the legal side. §2002:9.1.16 p2 lists RELEASE
      *> among "the only statements that may reference a sort file", and
      *> WRK-FILE is a sort file: a SORT statement names it. A MERGE
      *> statement of the same program names it too, which takes no
      *> RELEASE away from the SORT's input procedure. The SORT writes
      *> A C to OUT-A; the MERGE of OUT-A and OUT-B
      *> (B) returns A B C. Fails if the file is taken for a merge file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7681L.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-A ASSIGN TO "P7681LA".
           SELECT OUT-B ASSIGN TO "P7681LB".
           SELECT WRK-FILE ASSIGN TO "P7681LW".
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-A.
       01  REC-A PIC X.
       FD  OUT-B.
       01  REC-B PIC X.
       SD  WRK-FILE.
       01  WRK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT WRK-FILE ON ASCENDING KEY WRK-REC
               INPUT PROCEDURE IS IN-PROC
               GIVING OUT-A
           OPEN OUTPUT OUT-B
           MOVE "B" TO REC-B
           WRITE REC-B
           CLOSE OUT-B
           MERGE WRK-FILE ON ASCENDING KEY WRK-REC
               USING OUT-A OUT-B
               OUTPUT PROCEDURE IS OUT-PROC
           STOP RUN.
       IN-PROC.
           MOVE "C" TO WRK-REC RELEASE WRK-REC
           MOVE "A" TO WRK-REC RELEASE WRK-REC.
       OUT-PROC.
           PERFORM UNTIL WS-EOF = "Y"
               RETURN WRK-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY WRK-REC
               END-RETURN
           END-PERFORM.
