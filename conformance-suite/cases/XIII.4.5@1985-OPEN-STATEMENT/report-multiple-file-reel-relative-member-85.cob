      *>--- conformance-case
      *> id: report-multiple-file-reel-relative-member-85
      *> rules: [1985-GR-XIII.4.5.4-13]
      *> flag: {kind: syntax, at: [85], why: "the organization of each file of the reel is in the program", conflict: "the OPEN of a file of the reel and the file control entry of another file of the reel"}
      *> control: report-multiple-file-reel-relative-member-85-control
      *> requires: [A.4.11, multiple-file-tape-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XIII.4.5.4 GR13c: "Whenever a set of files resides on a
      *> multiple file reel, and one of this set of files is referenced
      *> in an OPEN statement, the following rules apply:" ... "Each of
      *> the files must be a sequential file." The MULTIPLE FILE TAPE
      *> clause puts F2, a relative file, on the reel of the report
      *> file F1, so the OPEN of F1 breaks the rule. The two lines
      *> marked << disagree. The report twin of
      *> pb6389-multiple-file-reel-relative-member-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A3MFR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "A3MFRA.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F2 ASSIGN TO "A3MFRB.DAT"
<<             ORGANIZATION IS RELATIVE.
       I-O-CONTROL.
           MULTIPLE FILE TAPE CONTAINS F1 POSITION 1
               F2 POSITION 2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1 REPORT IS RP.
       FD  F2.
       01  F2-R PIC X(4).
       REPORT SECTION.
       RD  RP.
       01  DTL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           02 COLUMN NUMBER IS 1 PIC X(3) VALUE "ONE".
       PROCEDURE DIVISION.
       P1.
<<         OPEN OUTPUT F1.
           INITIATE RP.
           GENERATE DTL.
           TERMINATE RP.
           CLOSE F1.
           DISPLAY "WRITTEN".
           STOP RUN.
