      *>--- conformance-case
      *> id: g2asg01_assign_using_content
      *> rules: [2002-GR-12.3.4.3-4, 2014-GR-12.4.4.3-4,
      *>    2002-FMT-12.3.4.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.3 GR4 - "When the USING phrase is specified, the
      *> meaning and rules for the allowable content of the data item
      *> referenced by data-name-1 are defined by the implementor. The
      *> consistency rules, if any, that apply between the content of
      *> the data item referenced by data-name-1 and either the
      *> specification of device-name-1 or the value of literal-1 are
      *> defined by the implementor."
      *>   cite.py --check "§2002:12.3.4.3 GR4" (both sentences) -> OK
      *> §2002:12.3.4.3 GR3b: with USING the connector "is associated
      *> with a physical file identified by the content of the data item
      *> referenced by data-name-1"  -> cite.py OK §2002:12.3.4.3 GR3b
      *> The meaning of the content is the implementor's (GR4), so the
      *> program uses one content every implementation is expected to
      *> allow, a plain file name with no spaces, and reads the file
      *> back through the same connector: GR3b associates the connector
      *> with the file the content identifies, so what was written is
      *> what is read. Leading spaces, a literal beside USING, and a
      *> blank content are the implementor's to define and are not
      *> shown.
      *>                         => OPENA=00 / READA=00 AAAA
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ASG01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT DYN ASSIGN USING WS-NAME
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST-D.
       DATA DIVISION.
       FILE SECTION.
       FD  DYN.
       01  DYN-REC     PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-NAME     PIC X(20).
       01  ST-D        PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "G2ASGA.DAT" TO WS-NAME.
           OPEN OUTPUT DYN.
           DISPLAY "OPENA=" ST-D.
           MOVE "AAAA" TO DYN-REC. WRITE DYN-REC.
           CLOSE DYN.
           OPEN INPUT DYN.
           MOVE SPACES TO DYN-REC.
           READ DYN AT END CONTINUE END-READ.
           DISPLAY "READA=" ST-D " " DYN-REC.
           CLOSE DYN.
           STOP RUN.
