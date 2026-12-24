      *>--- conformance-case
      *> id: pb7235-default-dynamic-capacity-occurrence
      *> rules: [GR-13.18.17.4-1, GR-13.18.17.4-2, GR-13.18.64.4-3,
      *>    GR-13.18.18.4-3, DOC-A.4.14-2, DOC-A.4.14-8]
      *> accept: {from: 2023}
      *> requires: [A.4.4, A.4.14]
      *> source-format: fixed
      *>---
      *> An element of a dynamic-capacity table (§2023:8.5.1.9) whose
      *> DEFAULT identifier names the table's VARYING counter, so its
      *> default depends on the occurrence: LINE-NO is 1, 2, 3 for the
      *> three occurrences (§2023:13.18.64.4 GR3), and the default of
      *> LINE-CODE (n) is "the value of the data item referenced by
      *> identifier-1" (§2023:13.18.17.4 GR2), CODE-ENTRY (n). It is
      *> established where LINE-CODE (n) contains all spaces (GR1a) and
      *> moved by the DESTINATION clause (§2023:13.18.18.4 GR3): lines
      *> 1 and 3 hold spaces, line 2 "WXYZ": AAAA WXYZ CCCC.
      *> (The default was refused, COBOL7363: kb/Work PB7235.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7235DC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CODE-TABLE.
           05  CODE-ENTRY      PIC X(4) OCCURS 5.
       01  ORDER-RECORD.
           05  ORDER-LINE      OCCURS DYNAMIC CAPACITY IN LINE-COUNT
                               VARYING LINE-NO.
               10  LINE-CODE   PIC X(4) DEFAULT CODE-ENTRY (LINE-NO)
                               DESTINATION OUT-CODE (LINE-NO).
       01  OUT-TABLE.
           05  OUT-CODE        PIC X(4) OCCURS 5.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           MOVE "AAAABBBBCCCCDDDDEEEE" TO CODE-TABLE
           MOVE ALL "-" TO OUT-TABLE
           MOVE SPACES TO LINE-CODE (1)
           MOVE "WXYZ" TO LINE-CODE (2)
           MOVE SPACES TO LINE-CODE (3)
           VALIDATE ORDER-RECORD
           DISPLAY OUT-CODE (1) " " OUT-CODE (2) " " OUT-CODE (3) " "
                   OUT-CODE (4)
           STOP RUN.
