      *>--- conformance-case
      *> id: GR-12_3_7_4-18
      *> rules: [GR-12.3.7.4-18, GR-12.3.7.1-p1, SR-8.10-T3.4,
      *>    SR-8.10-T3.14, SR-8.10-T3.22, SR-8.10-T3.15,
      *>    2014-GR-12.3.6.3-18, 2014-FMT-13.18.19.1,
      *>    2014-SR-8.10-T1.52, 2014-SR-8.10-T1.62, 2014-SR-8.10-T1.63,
      *>    FMT-12.3.7.2]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:12.3.7.4 GR18 (SPECIAL-NAMES paragraph). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:12.3.7.4 GR18) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> PREFIXED and SIGNED PREFIXED hold up to 4294967295 and
      *> 2147483647 characters: 70000 fit in both. A compiler that
      *> gives every length field two bytes shows another length.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DLSPFX2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DYNAMIC LENGTH STRUCTURE DLS-USP IS SHORT PREFIXED
           DYNAMIC LENGTH STRUCTURE DLS-SSP IS SIGNED SHORT PREFIXED
           DYNAMIC LENGTH STRUCTURE DLS-UP IS PREFIXED
           DYNAMIC LENGTH STRUCTURE DLS-SP IS SIGNED PREFIXED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-SRC      PIC X(65535) VALUE ALL "A".
       01  WS-DYN-U    PIC X DYNAMIC LENGTH DLS-USP LIMIT 65535.
       01  WS-DYN-S    PIC X DYNAMIC LENGTH DLS-SSP LIMIT 32767.
       01  WS-SRC-L    PIC X(70000) VALUE ALL "B".
       01  WS-DYN-UL   PIC X DYNAMIC LENGTH DLS-UP LIMIT 70000.
       01  WS-DYN-SL   PIC X DYNAMIC LENGTH DLS-SP LIMIT 70000.
       01  WS-LEN      PIC 9(5).
       01  WS-LEN-E PIC ZZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE WS-SRC TO WS-DYN-U
           MOVE FUNCTION LENGTH(WS-DYN-U) TO WS-LEN
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY WS-LEN-E
           MOVE WS-SRC(1:32767) TO WS-DYN-S
           MOVE FUNCTION LENGTH(WS-DYN-S) TO WS-LEN
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY WS-LEN-E
           MOVE WS-SRC-L TO WS-DYN-UL
           MOVE FUNCTION LENGTH(WS-DYN-UL) TO WS-LEN
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY WS-LEN-E
           MOVE WS-SRC-L TO WS-DYN-SL
           MOVE FUNCTION LENGTH(WS-DYN-SL) TO WS-LEN
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY WS-LEN-E
           STOP RUN.
