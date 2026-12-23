      *>--- conformance-case
      *> id: 2014-DOC-A_1-203
      *> rules: [2014-DOC-A.1-203]
      *> accept: [2014]
      *> source-format: fixed
      *>---
      *> §2014:14.9.47.2 SR16: "When mnemonic-name-1 is specified, the name is
      *> associated with a feature-name specified by the implementor." The
      *> determination (A.1 item 221 of 2023, shared by 2014-DOC-A.1-203):
      *> the feature-names are C01, the next page, and CSP, no advance.
      *> The file is read back a character at a time and each code printed:
      *>  12           C01: a form feed
      *>  65 65 65     the record AAA
      *>  13           CSP: a carriage return and no line feed
      *>  66 66 66     the record BBB
      *>  10           the line end written when the file is closed.
      *> A compiler that took either name for one line would print 10 in
      *> place of 12 or 13.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A1203.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           C01 IS TOP-PAGE
           CSP IS NO-SPACE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "d14a1203.txt" ORGANIZATION IS SEQUENTIAL.
           SELECT G ASSIGN TO "d14a1203.txt" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(3).
       FD G.
       01 G-REC PIC X.
       WORKING-STORAGE SECTION.
       01 N PIC 99.
       01 E PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "AAA" TO F-REC
           WRITE F-REC AFTER ADVANCING TOP-PAGE
           MOVE "BBB" TO F-REC
           WRITE F-REC AFTER ADVANCING NO-SPACE
           CLOSE F
           OPEN INPUT G
           PERFORM UNTIL E = "Y"
               READ G AT END MOVE "Y" TO E
                   NOT AT END
                       COMPUTE N = FUNCTION ORD(G-REC) - 1
                       DISPLAY N
               END-READ
           END-PERFORM
           CLOSE G
           STOP RUN.
