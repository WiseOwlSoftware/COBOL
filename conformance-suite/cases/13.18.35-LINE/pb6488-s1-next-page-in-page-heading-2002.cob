*>--- conformance-case
*> id: pb6488-s1-next-page-in-page-heading-2002
*> rules: [SR-13.18.35.3-8]
*> source-format: free
*> portable: unverified
*>---
*> A NEXT PAGE PHRASE IN A PAGE HEADING CITES THE RULE OF THE EDITION COMPILED AT (kb/Work PB6488). §2002:13.16.33.2 SR8: "The NEXT PAGE phrase may appear only in the description of a body group or a report footing."
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6488S1NEXTPAGEINPAGE2002.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "P6488S1NEXTPAGEINPAGE2002.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES.
       01  PH-1 TYPE PAGE HEADING LINE 1 ON NEXT PAGE.
           05  COLUMN 1 PIC X(4) VALUE "HEAD".
       01  DE-1 TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(4) VALUE "BODY".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DE-1.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
