      *>--- conformance-case
      *> id: external_file_of_two_programs_without_global
      *> rules: [SR-13.18.27.3-3, GR-14.6.2.3.2-L2.3,
      *>    2014-GR-14.6.2.1.2.1-L2.2, 2002-GR-14.5.2.1.2.1-L2.2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.27.3 SR3: a file without the GLOBAL clause is not
      *> referenced by the input-output statements of a contained
      *> program "unless they are defined as external files in each of
      *> the source elements in which they are referenced." Both
      *> programs describe XF as an external file. The containing
      *> program writes the file, opens it again and reads the first
      *> record. The contained program reads the second record with the
      *> same file connector, and the record area is the area of both
      *> programs (§2023:13.18.22.4 GR4).
      *> §2023:14.6.2.3.2: only the "internal file connectors" of a
      *> program are set to not be in any open mode when it is placed in
      *> its initial state. XF is external, so it is still open when
      *> XFINNER is activated the first time. Fails if that activation
      *> takes XF out of its open mode.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XFOUTER.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "xfouter.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  XF IS EXTERNAL.
       01  XF-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT XF.
           MOVE "ONE1" TO XF-REC.
           WRITE XF-REC.
           MOVE "TWO2" TO XF-REC.
           WRITE XF-REC.
           CLOSE XF.
           OPEN INPUT XF.
           READ XF AT END DISPLAY "EARLY END".
           DISPLAY "OUTER " XF-REC.
           CALL "XFINNER".
           DISPLAY "OUTER " XF-REC.
           READ XF AT END DISPLAY "AT END".
           CLOSE XF.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XFINNER.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "xfouter.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  XF IS EXTERNAL.
       01  XF-REC PIC X(4).
       PROCEDURE DIVISION.
       INNER-P.
           READ XF AT END DISPLAY "EARLY END".
           DISPLAY "INNER " XF-REC.
           EXIT PROGRAM.
       END PROGRAM XFINNER.
       END PROGRAM XFOUTER.
