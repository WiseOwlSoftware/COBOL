      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1989-AR-A_2_30_3-1
      *> rules: [1989-AR-A.2.30.3-1]
      *> accept: [85]
      *>---
      *> §1989:A.2.30.3 AR1 (THE NUMVAL-C FUNCTION). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMVALC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-E PIC Z,ZZ9.99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE WS-E = FUNCTION NUMVAL-C (" $1,234.56 " "$").
           DISPLAY WS-E.
           EXIT PROGRAM.
       END PROGRAM NUMVALC.
      *>--- test
      *> id: pb5344-numval-c-argument-2-edge-spaces-85
      *> rules: [1989-AR-A.2.30.3-1]
      *> accept: [85]
      *>---
      *> kb/Work PB5344. "cs is the string of one or more characters
      *> specified by argument-2" (§1989:A.2.30.3 AR1, cite.py: OK), so
      *> CS PIC X(3) VALUE "$" is the string "$  ". AR1's formats put
      *> [space] around cs, so "$  123.45" conforms whether cs is "$  "
      *> or the trimmed "$", and its value is 123.45 at either reading;
      *> the readings differ only on an argument-1 that conforms to
      *> neither, whose result is undefined (§1989:A.1.2.2). WiseOwl
      *> trims argument-2's edge spaces at every edition (docs/conformance,
      *> the PB5344 entry). This case pins the conforming value only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5344N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CS PIC X(3) VALUE "$".
       01 A1 PIC X(10) VALUE "$  123.45".
       01 N PIC S9(5)V99 SIGN LEADING SEPARATE.
       01  N-E PIC +99999.99.
       PROCEDURE DIVISION.
       P0.
           COMPUTE N = FUNCTION NUMVAL-C (A1, CS).
           MOVE N TO N-E
           DISPLAY "A1 " N-E.
           EXIT PROGRAM.
       END PROGRAM PB5344N.
      *>--- test
      *> id: pb5161_numval_c_currency_content_85
      *> rules: [1989-AR-A.2.30.3-1, 1989-AR-A.2.30.3-4]
      *> accept: [85]
      *>---
      *> kb/Work PB5161 - the 1989 intrinsic function module puts no
      *> rule on the CHARACTERS of NUMVAL-C's argument-2.
      *>
      *> §1989:A.2.30.3 AR4 (cite.py --check): "Argument-2, if
      *> specified, must be a nonnumeric literal or alphanumeric data
      *> item"; AR1: "cs is the string of one or more characters
      *> specified by argument-2", in the two formats [space] [+|-]
      *> [space] [cs] [space] digits and [space] [cs] [space] digits
      *> [space] [+|-|CR|DB] [space]; §1989:A.2.30.4: "The returned
      *> value is the numeric value represented by argument-1".
      *> So "Fr." (a period), "CRC" (the letters CR), "C1" (a digit)
      *> and "DB" are currency strings, as a literal and as a data
      *> item. Each line fails if the 2002 content rule (refused
      *> COBOL1627, or 0 for a data item) is applied at 85; the
      *> fourth and fifth also fail if the scan does not take cs
      *> before the digits and the sign.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5161A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC S9(5)V99.
       01 WS-E PIC -9(5).99.
       01 WS-F PIC X(3) VALUE "Fr.".
       01 WS-B PIC X(8) VALUE "Fr.12.50".
       01 WS-C PIC X(3) VALUE "CRC".
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE WS-N = FUNCTION NUMVAL-C ("Fr.12.50" "Fr.").
           MOVE WS-N TO WS-E.
           DISPLAY WS-E.
           COMPUTE WS-N = FUNCTION NUMVAL-C (WS-B WS-F).
           MOVE WS-N TO WS-E.
           DISPLAY WS-E.
           COMPUTE WS-N = FUNCTION NUMVAL-C ("CRC1,234.50" WS-C).
           MOVE WS-N TO WS-E.
           DISPLAY WS-E.
           COMPUTE WS-N = FUNCTION NUMVAL-C ("C17.25CR" "C1").
           MOVE WS-N TO WS-E.
           DISPLAY WS-E.
           COMPUTE WS-N = FUNCTION NUMVAL-C (" - DB 3.5" "DB").
           MOVE WS-N TO WS-E.
           DISPLAY WS-E.
           EXIT PROGRAM.
       END PROGRAM PB5161A.
      *>--- test
      *> id: g85_bf41_04
      *> rules: [1989-AR-A.2.30.3-2]
      *> accept: [85]
      *>---
      *> §1989:A.2.30.3 AR2 - with DECIMAL-POINT IS COMMA "the
      *> functions of the comma and decimal point in argument-1 are
      *> reversed": the comma is the decimal point and the period the
      *> optional grouping separator. Each value is the numeric value
      *> represented (§1989:A.2.30.4 RV1), times 100 into C, PIC -9(9)
      *> (an integer picture, so the PICTURE exchange of
      *> §1985:VI.4.5.4 GR12 plays no part in the display):
      *>   C1 "$1.234,56"      1234.56     ->  000123456
      *>   C2 "1.000.000,5-"   -1000000.5  -> -100000050
      *>   C3 " $ 12,75 "      12.75       ->  000001275
      *>   C4 ",5"             0.5         ->  000000050
      *> Without the reversal C1 reads 1.234 (or fails on ",56"), C2
      *> fails on its second period, C3 reads 1275, C4 fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF4104.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ARG             PIC X(9) VALUE " $ 12,75 ".
       01  C               PIC -9(9).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE C = FUNCTION NUMVAL-C ("$1.234,56") * 100.
           DISPLAY "C1=" C.
           COMPUTE C = FUNCTION NUMVAL-C ("1.000.000,5-") * 100.
           DISPLAY "C2=" C.
           COMPUTE C = FUNCTION NUMVAL-C (ARG) * 100.
           DISPLAY "C3=" C.
           COMPUTE C = FUNCTION NUMVAL-C (",5") * 100.
           DISPLAY "C4=" C.
           EXIT PROGRAM.
       END PROGRAM G85BF4104.
      *>--- test
      *> id: 1989-AR-A_2_30_3-3
      *> rules: [1989-AR-A.2.30.3-3]
      *> accept: [85]
      *>---
      *> §1989:A.2.30.3 AR3 (THE NUMVAL-C FUNCTION). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NVC18.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-ARG    PIC X(24) VALUE "$123,456,789,012,345,678".
       01  WS-RES    PIC 9(18).
       01  WS-RES-E PIC ZZZZZZZZZZZZZZZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE WS-RES = FUNCTION NUMVAL-C (WS-ARG).
           MOVE WS-RES TO WS-RES-E
           DISPLAY WS-RES-E.
           EXIT PROGRAM.
       END PROGRAM NVC18.
      *>--- test
      *> id: 1989-AR-A_2_30_3-4
      *> rules: [1989-AR-A.2.30.3-4]
      *> portable: unverified
      *>---
      *> §1989:A.2.30.3 AR4 (THE NUMVAL-C FUNCTION). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL1627 there; a compiler that accepts it fails.
      *> Placed from written and run by the triage of the drafts that
      *> did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NVC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(8) VALUE "$123.45".
       01 WS-N PIC 9(5)V99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE WS-N = FUNCTION NUMVAL-C(WS-A, 5).
           DISPLAY WS-N.
           STOP RUN.
      *>--- test
      *> id: g85_bf41_05
      *> rules: [1989-AR-A.2.30.3-5]
      *> accept: [85]
      *>---
      *> §1989:A.2.30.3 AR5 - "If argument-2 is not specified, the
      *> character used for cs is the currency symbol specified for
      *> the program": here CURRENCY SIGN IS "#" (§1985:VI.4.5.4 GR11),
      *> so "#" is cs and is ignored as a currency sign. Values (RV1:
      *> the numeric value represented) times 100 into C, PIC -9(9):
      *>   C1 "#1,234.50"     1234.5    ->  000123450
      *>   C2 " - # 7.25"     -7.25     -> -000000725
      *>   C3 "#12.5-"        -12.5     -> -000001250
      *>   C4 ARG "  #  99 "  99        ->  000009900
      *> An implementation that took "$" (the default currency sign)
      *> for cs would find "#" in no permitted position.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF4105.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "#".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ARG             PIC X(8) VALUE "  #  99 ".
       01  C               PIC -9(9).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE C = FUNCTION NUMVAL-C ("#1,234.50") * 100.
           DISPLAY "C1=" C.
           COMPUTE C = FUNCTION NUMVAL-C (" - # 7.25") * 100.
           DISPLAY "C2=" C.
           COMPUTE C = FUNCTION NUMVAL-C ("#12.5-") * 100.
           DISPLAY "C3=" C.
           COMPUTE C = FUNCTION NUMVAL-C (ARG) * 100.
           DISPLAY "C4=" C.
           EXIT PROGRAM.
       END PROGRAM G85BF4105.
      *>--- test
      *> id: g85_bf41_06
      *> rules: [1989-AR-A.2.30.3-5]
      *> accept: [85]
      *>---
      *> §1989:A.2.30.3 AR5 - "If argument-2 is not specified, the
      *> character used for cs is the currency symbol specified for
      *> the program": with no CURRENCY SIGN clause the currency
      *> symbol is identical to the currency sign "$" (the 1985
      *> glossary entry Currency Symbol), so "$" is cs. Values (RV1)
      *> times 100 into C, PIC -9(9):
      *>   C1 "$5,000.01"   5000.01   ->  000500001
      *>   C2 "-$.99"       -0.99     -> -000000099
      *> A leg fails when "$" is not taken as cs without argument-2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF4106.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C               PIC -9(9).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE C = FUNCTION NUMVAL-C ("$5,000.01") * 100.
           DISPLAY "C1=" C.
           COMPUTE C = FUNCTION NUMVAL-C ("-$.99") * 100.
           DISPLAY "C2=" C.
           EXIT PROGRAM.
       END PROGRAM G85BF4106.
      *>--- test
      *> id: 1989-FMT-A_2_30_2
      *> rules: [1989-FMT-A.2.30.2]
      *> accept: [85]
      *>---
      *> §1989:A.2.30.2 (THE NUMVAL-C FUNCTION). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NVC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-NUM PIC 9(4)V99.
       01 W-ED  PIC 9(4).99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE W-NUM = FUNCTION NUMVAL-C ("$1,234.56").
           MOVE W-NUM TO W-ED.
           DISPLAY W-ED.
           COMPUTE W-NUM = FUNCTION NUMVAL-C ("#99.00" "#").
           MOVE W-NUM TO W-ED.
           DISPLAY W-ED.
           EXIT PROGRAM.
       END PROGRAM NVC.
      *>--- test
      *> id: 1989-GR-A_2_30_1-p1
      *> rules: [1989-GR-A.2.30.1-p1]
      *> accept: [85]
      *>---
      *> §1989:A.2.30.1 p1 (THE NUMVAL-C FUNCTION). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-21.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S21NUMC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(6)V9(6) VALUE 0.
       01 W PIC S9(6)V9(6) VALUE 0.
       01 X PIC X(30) VALUE SPACES.
       01 A1 PIC A(3) VALUE "DOG".
       01 A2 PIC A(3) VALUE "CAT".
       01 C1 PIC X VALUE LOW-VALUE.
       01 E PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       P-1.
           COMPUTE R = FUNCTION NUMVAL-C(" $1,234.56 ").
           IF NOT (R = 1234.56)
               DISPLAY "BAD NC1" MOVE 1 TO E.
           COMPUTE R = FUNCTION NUMVAL-C("EU1,000.5" "EU").
           IF NOT (R = 1000.5)
               DISPLAY "BAD NC2" MOVE 1 TO E.
           COMPUTE W = FUNCTION NUMVAL-C("$4") + 0.
           IF E = 0 DISPLAY "S21NUMC OK" ELSE DISPLAY "S21NUMC FAIL".
           EXIT PROGRAM.
       END PROGRAM S21NUMC.
      *>--- test
      *> id: g85_f38_05
      *> rules: [1989-RV-A.2.30.4-1]
      *> accept: [85]
      *>---
      *> §1989:A.2.30.4 RV1 - NUMVAL-C returns the numeric value its
      *> argument represents, over §1989:A.2.30.3 AR1's two formats:
      *> the program's currency symbol $ when argument-2 is absent
      *> (§1989:A.2.30.3 AR5), a multi-character cs given by
      *> argument-2, commas before the decimal point (ignored per
      *> §1989:A.2.30.1), a leading sign, and the trailing CR and DB
      *> forms. Each value is shown through -9(5).9(4): a comma read
      *> as a decimal point, a lost sign or a currency string not
      *> skipped changes a line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3805.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-E         PIC -9(5).9(4).
       01  W-CS        PIC X(3) VALUE "USD".
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE W-E = FUNCTION NUMVAL-C ("$1,234.56").
           DISPLAY "C1 " W-E.
           COMPUTE W-E = FUNCTION NUMVAL-C (" - $ 12.5").
           DISPLAY "C2 " W-E.
           COMPUTE W-E = FUNCTION NUMVAL-C ("USD 1,000" W-CS).
           DISPLAY "C3 " W-E.
           COMPUTE W-E = FUNCTION NUMVAL-C ("1,234.5CR").
           DISPLAY "C4 " W-E.
           COMPUTE W-E = FUNCTION NUMVAL-C ("$.75 DB").
           DISPLAY "C5 " W-E.
           COMPUTE W-E = FUNCTION NUMVAL-C ("  42  ").
           DISPLAY "C6 " W-E.
           EXIT PROGRAM.
       END PROGRAM G85F3805.
