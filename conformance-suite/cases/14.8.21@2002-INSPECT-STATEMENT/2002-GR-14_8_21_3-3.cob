      *>--- conformance-case
      *> id: 2002-GR-14_8_21_3-3
      *> rules: [2002-GR-14.8.21.3-3, 1985-GR-VI.6.18.4-3,
      *>    2014-GR-14.9.21.3-4, GR-14.9.22.4-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2002:14.8.21.3 GR3 b): an unsigned numeric or
      *> numeric-edited item "is inspected as though it had been
      *> redefined as alphanumeric": 12021 holds two 2s, and 7.5 in
      *> ZZ9.99 is two spaces, 7, a point, 50. GR3 d): a signed
      *> numeric item "is inspected as though it had been moved to an
      *> unsigned numeric data item with length equal to the length
      *> of the signed item excluding any separate sign position", so
      *> -1201 is the four characters 1201 whatever its sign's place:
      *> two 1s, four characters, no hyphen. A compiler that inspects
      *> the stored bytes counts the separate sign, or misses the
      *> last 1 of the item whose sign is held in that digit. The
      *> separate sign leads in WS-L and trails in WS-T.
      *> An alphanumeric-edited item is inspected as redefined as
      *> alphanumeric: AB/CD holds one slash, which is replaced. An
      *> alphabetic item is a character-string: ABACA has three As.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPGR3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM PIC 9(5) VALUE 12021.
       01 WS-ED  PIC ZZ9.99.
       01 WS-S   PIC S9(4) VALUE -1201.
       01 WS-L   PIC S9(4) SIGN LEADING SEPARATE VALUE -1201.
       01 WS-T   PIC S9(4) SIGN TRAILING SEPARATE VALUE -1201.
       01 WS-AS PIC XX/XX.
       01 WS-AL PIC A(5) VALUE "ABACA".
       01 C1 PIC 9 VALUE 0.
       01 C2 PIC 9 VALUE 0.
       01 C3 PIC 9 VALUE 0.
       01 E1 PIC X.
       01 E2 PIC X.
       01 E3 PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT WS-NUM TALLYING C1 FOR ALL "2"
           MOVE C1 TO E1
           DISPLAY "UNSIGNED " E1
           MOVE 7.5 TO WS-ED
           MOVE 0 TO C1
           INSPECT WS-ED TALLYING C1 FOR ALL " " C2 FOR ALL "."
           MOVE C1 TO E1
           MOVE C2 TO E2
           DISPLAY "EDITED " E1 " " E2
           MOVE 0 TO C1 C2 C3
           INSPECT WS-S TALLYING C1 FOR ALL "1"
           INSPECT WS-S TALLYING C2 FOR CHARACTERS
           INSPECT WS-S TALLYING C3 FOR ALL "-"
           PERFORM SHOW
           MOVE 0 TO C1 C2 C3
           INSPECT WS-L TALLYING C1 FOR ALL "1"
           INSPECT WS-L TALLYING C2 FOR CHARACTERS
           INSPECT WS-L TALLYING C3 FOR ALL "-"
           PERFORM SHOW
           MOVE 0 TO C1 C2 C3
           INSPECT WS-T TALLYING C1 FOR ALL "1"
           INSPECT WS-T TALLYING C2 FOR CHARACTERS
           INSPECT WS-T TALLYING C3 FOR ALL "-"
           PERFORM SHOW
           MOVE "ABCD" TO WS-AS
           INSPECT WS-AS REPLACING ALL "/" BY "-"
           DISPLAY "ALPHANUMERIC-EDITED " WS-AS
           MOVE 0 TO C1
           INSPECT WS-AL TALLYING C1 FOR ALL "A"
           MOVE C1 TO E1
           DISPLAY "ALPHABETIC " E1
           STOP RUN.
       SHOW.
           MOVE C1 TO E1
           MOVE C2 TO E2
           MOVE C3 TO E3
           DISPLAY "SIGNED " E1 " " E2 " " E3.
