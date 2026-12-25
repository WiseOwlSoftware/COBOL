      *>--- conformance-case
      *> id: GR-13_18_60_4-12
      *> rules: [GR-13.18.60.4-12, SR-8.10-T3.30, SR-8.10-T3.15,
      *>    DOC-A.3-16, 2002-SR-13.16.61.2-2, 2002-SR-8.10-T1.54]
      *> accept: {from: 2002}
      *> requires: [A.3-16]
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.4 GR12 (USAGE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BINUSG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BC-S USAGE BINARY-CHAR SIGNED VALUE -127.
       01 BC-U USAGE BINARY-CHAR UNSIGNED VALUE 255.
       01 BS-S USAGE BINARY-SHORT SIGNED VALUE 32767.
       01 BS-U USAGE BINARY-SHORT UNSIGNED VALUE 65535.
       01 BL-S USAGE BINARY-LONG SIGNED VALUE -2147483647.
       01 BL-U USAGE BINARY-LONG UNSIGNED VALUE 0.
       01 BD-S USAGE BINARY-DOUBLE SIGNED
             VALUE 9223372036854775807.
       01 BD-U USAGE BINARY-DOUBLE UNSIGNED
             VALUE 18446744073709551615.
       01 E3S PIC +9(3).
       01 E3U PIC 9(3).
       01 E5S PIC +9(5).
       01 E5U PIC 9(5).
       01 E10S PIC +9(10).
       01 E10U PIC 9(10).
       01 E19S PIC +9(19).
       01 E20U PIC 9(20).
       01  E3U-E PIC ZZ9.
       01  E5U-E PIC ZZZZ9.
       01  E10U-E PIC ZZZZZZZZZ9.
       01  E20U-E PIC ZZZZZZZZZZZZZZZZZZZ9.
       PROCEDURE DIVISION.
           COMPUTE BL-U = 4294967294 + 1
           MOVE BC-S TO E3S
           DISPLAY E3S
           MOVE BC-U TO E3U
           MOVE E3U TO E3U-E
           DISPLAY E3U-E
           MOVE BS-S TO E5S
           DISPLAY E5S
           MOVE BS-U TO E5U
           MOVE E5U TO E5U-E
           DISPLAY E5U-E
           MOVE BL-S TO E10S
           DISPLAY E10S
           MOVE BL-U TO E10U
           MOVE E10U TO E10U-E
           DISPLAY E10U-E
           MOVE BD-S TO E19S
           DISPLAY E19S
           MOVE BD-U TO E20U
           MOVE E20U TO E20U-E
           DISPLAY E20U-E
           STOP RUN.
