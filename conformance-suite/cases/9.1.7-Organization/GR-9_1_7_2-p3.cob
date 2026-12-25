      *>--- conformance-case
      *> id: GR-9_1_7_2-p3
      *> rules: [GR-9.1.7.2-p3]
      *> accept: {from: 2023}
      *> files: [NODELIM.DAT]
      *> source-format: fixed
      *>---
      *> §2023:9.1.7.2: "In line sequential files the length of each
      *> record is determined by the number of characters between the
      *> preceding line delimiter and the following line delimiter or
      *> the end of file if no line delimiter is present".
      *> The harness stages NODELIM.DAT, a file of three lines: XYZ,
      *> ABCDE and QR. A line end stands after the first two; the file
      *> ends directly after QR. The item of the DEPENDING phrase holds
      *> the length of each record: 3, 5 and 2, and then the file is
      *> at its end.
      *> Fails if a last line without a line delimiter is lost (the
      *> end instead of QR), or if its length is another one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LSLEN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "NODELIM.DAT"
               ORGANIZATION IS LINE SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F RECORD IS VARYING IN SIZE FROM 1 TO 8 CHARACTERS
           DEPENDING ON L.
       01 F-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 L PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN INPUT F
           PERFORM 4 TIMES
               READ F
                   AT END DISPLAY "END " FS
                   NOT AT END DISPLAY L (1:1) " " F-REC (1:L) " " FS
               END-READ
           END-PERFORM
           CLOSE F
           STOP RUN.
