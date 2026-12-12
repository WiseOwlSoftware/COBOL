      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5973-hidden-global-file-qualifies-85
      *> rules: [1985-GR-X.1.3.8.2-1, 1985-GR-X.1.3.8.2-2]
      *> accept: [85]
      *>---
      *> kb/Work PB5973. §1985:X.1.3.8.2 GR1 (cite.py: OK): the set of
      *> names is every name of program B and every global name of
      *> its containers, and "the normal rules for qualification and
      *> any other rules for uniqueness of reference are applied
      *> until one or more objects is identified"; GR2 (cite.py: OK):
      *> "If only one object is identified, it is the referenced
      *> object." P73FI declares its own file FA, which hides the
      *> container's GLOBAL FA as a file reference, but qualification
      *> runs over the whole set first: FX OF FREC OF FA reaches only
      *> the container's FX (P73FI's FA holds BREC), so it names that
      *> item, and MOVE "QQQ" changes the container's record. G and
      *> CV are declared by both: an unqualified G is P73FI's own (LOC),
      *> X OF G only the container's subordinate (OUX), and C OF CV only
      *> the container's level-88 (CV is 1). After the CALL the
      *> container shows its record: QQQ. A compiler that resolves the
      *> file qualifier only among the files a reference to FA could
      *> name refuses FX OF FREC OF FA at translation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P73FO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "p73fa.dat".
       DATA DIVISION.
       FILE SECTION.
       FD FA GLOBAL.
       01 FREC.
          05 FX PIC X(3).
       WORKING-STORAGE SECTION.
       01 G GLOBAL.
          05 X PIC X(3) VALUE "OUX".
       01 CV PIC 9 VALUE 1 GLOBAL.
          88 C VALUE 1.
       PROCEDURE DIVISION.
       P-1.
           OPEN OUTPUT FA
           MOVE "OLD" TO FX
           CALL "P73FI"
           DISPLAY "O FREC=" FREC
           CLOSE FA
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P73FI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "p73fb.dat".
       DATA DIVISION.
       FILE SECTION.
       FD FA.
       01 BREC PIC X(3).
       WORKING-STORAGE SECTION.
       01 G PIC X(3) VALUE "LOC".
       01 CV PIC X VALUE "Z".
       PROCEDURE DIVISION.
       I-1.
           DISPLAY "I G=" G
           DISPLAY "I XG=" X OF G
           IF C OF CV DISPLAY "I C TRUE" ELSE DISPLAY "I C FALSE".
           MOVE "QQQ" TO FX OF FREC OF FA
           EXIT PROGRAM.
       END PROGRAM P73FI.
       END PROGRAM P73FO.
      *>--- test
      *> id: pb5975-qualified-global-data-beside-own-index-85
      *> rules: [1985-GR-X.1.3.8.2-1, 1985-GR-X.1.3.8.2-2]
      *> accept: [85]
      *>---
      *> kb/Work PB5975 review R1-1. §1985:X.1.3.8.2 GR1 (cite.py: OK):
      *> over the set of program B's names and its containers' global
      *> names "the normal rules for qualification and any other rules
      *> for uniqueness of reference are applied until one or more
      *> objects is identified"; GR2 (cite.py: OK): "If only one object
      *> is identified, it is the referenced object." The container
      *> declares 01 G GLOBAL with 02 X; the contained program P75QI
      *> declares its own index-name X (INDEXED BY X). X OF G there
      *> identifies only the container's X: the qualifier G reaches no
      *> index-name, and an index-name takes no qualifier at 85. So
      *> MOVE X OF G moves 7, while the unqualified X in SET and the
      *> subscript stays P75QI's own index (GR3a), selecting E (2) = B.
      *> A compiler that lets the own index-name claim the qualified
      *> reference refuses X OF G at translation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P75QO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G GLOBAL.
          02 X PIC 9 VALUE 7.
       PROCEDURE DIVISION.
       P-1.
           CALL "P75QI"
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P75QI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T VALUE "ABC".
          02 E PIC X OCCURS 3 INDEXED BY X.
       01 Y PIC 9 VALUE 0.
       01  Y-E PIC X.
       PROCEDURE DIVISION.
       I-1.
           MOVE X OF G TO Y
           MOVE Y TO Y-E
           DISPLAY "Y=" Y-E
           SET X TO 2
           DISPLAY "E=" E (X)
           EXIT PROGRAM.
       END PROGRAM P75QI.
       END PROGRAM P75QO.
      *>--- test
      *> id: pb5973-global-sum-counter-qualified-85
      *> rules: [1985-GR-X.1.3.8.2-1, 1985-GR-X.1.3.8.2-2, 1985-GR-X.1.3.8.2-3]
      *> accept: [85]
      *>---
      *> kb/Work PB5973. §1985:X.1.3.8.2 GR1 (cite.py: OK): over the set
      *> of program B's names and its containers' global names "the
      *> normal rules for qualification and any other rules for
      *> uniqueness of reference are applied until one or more objects
      *> is identified"; GR2 (cite.py: OK): "If only one object is
      *> identified, it is the referenced object."; GR3a (cite.py: OK):
      *> "If the name is declared in program B, the object in program B
      *> is the referenced object." The container's GLOBAL report R1
      *> has a sum counter TOT under CFG; P73SI declares its own data
      *> item TOT (77). An unqualified TOT in P73SI identifies both, and
      *> by GR3a names P73SI's own (77); TOT OF CFG identifies only the
      *> container's counter, which one DETAIL with WS-N 4 has summed to
      *> 4 (GR2). The container then reads its counter: 04. A compiler
      *> that drops the global counter because P73SI declares the
      *> spelling refuses TOT OF CFG at translation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P73SO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "p73s.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPF GLOBAL REPORT IS R1.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 0 GLOBAL.
       01 WS-T PIC 99 VALUE 0 GLOBAL.
       01  WS-T-E PIC Z9.
       REPORT SECTION.
       RD R1 GLOBAL CONTROL FINAL.
       01 DET TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC 9 SOURCE WS-N.
       01 CFG TYPE CF FINAL LINE PLUS 1.
          02 TOT COLUMN 1 PIC 99 SUM WS-N.
       PROCEDURE DIVISION.
       P-1.
           OPEN OUTPUT RPF
           INITIATE R1
           MOVE 4 TO WS-N
           GENERATE DET
           CALL "P73SI"
           MOVE TOT TO WS-T
           MOVE WS-T TO WS-T-E
           DISPLAY "O TOT=" WS-T-E
           TERMINATE R1
           CLOSE RPF
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P73SI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TOT PIC 99 VALUE 77.
       01  TOT-E PIC Z9.
       01  WS-T-E PIC Z9.
       PROCEDURE DIVISION.
       I-1.
           MOVE TOT TO TOT-E
           DISPLAY "I TOT=" TOT-E
           MOVE TOT OF CFG TO WS-T
           MOVE WS-T TO WS-T-E
           DISPLAY "I TOTCFG=" WS-T-E
           EXIT PROGRAM.
       END PROGRAM P73SI.
       END PROGRAM P73SO.
      *>--- test
      *> id: pb5973-hidden-global-names-qualify-counters-85
      *> rules: [1985-GR-X.1.3.8.2-1, 1985-GR-X.1.3.8.2-2, 1985-GR-X.1.3.8.2-3]
      *> accept: [85]
      *> main: yes
      *>---
      *> kb/Work PB5973 review R1-1. §1985:X.1.3.8.2 GR1 (cite.py: OK):
      *> over program B's names and its containers' global names "the
      *> normal rules for qualification and any other rules for
      *> uniqueness of reference are applied until one or more objects
      *> is identified"; GR2 (cite.py: OK): "If only one object is
      *> identified, it is the referenced object." The container's RD
      *> R1 is GLOBAL, so its LINE-COUNTER and PAGE-COUNTER are global
      *> names (§1985:X.4.4.4 GR1, cite.py: OK); its FD LF is GLOBAL
      *> with a LINAGE clause, so its LINAGE-COUNTER is a global name
      *> (§1985:X.4.2.4 GR1, cite.py: OK). P73QI declares its own data
      *> items R1 and LF, which an unqualified R1 or LF names there
      *> (GR3a, cite.py: OK: "If the name is declared in program B, the
      *> object in program B is the referenced object"), but only the
      *> container's report R1 and file LF have counters, so
      *> PAGE-COUNTER OF R1, LINE-COUNTER OF R1 and LINAGE-COUNTER OF LF
      *> each identify one object (GR2). After INITIATE R1 "LINE-COUNTER
      *> is set to zero" and "PAGE-COUNTER is set to one"
      *> (§1985:XIII.4.4.4 GR1, cite.py: OK); after OPEN OUTPUT LF "The
      *> value of LINAGE-COUNTER is automatically set to one"
      *> (§1985:VII.3.7.4 GR9, cite.py: OK). A compiler that resolves a
      *> counter's qualifier only among the names a reference to it
      *> could name refuses the three qualified counters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P73QO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "p73qr.rpt".
           SELECT LF ASSIGN TO "p73ql.dat".
       DATA DIVISION.
       FILE SECTION.
       FD RPF GLOBAL REPORT IS R1.
       FD LF GLOBAL LINAGE IS 10 LINES.
       01 LREC PIC X(4).
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 0 GLOBAL.
       REPORT SECTION.
       RD R1 GLOBAL PAGE LIMIT 20.
       01 DET TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC 9 SOURCE WS-N.
       PROCEDURE DIVISION.
       P-1.
           OPEN OUTPUT RPF LF
           INITIATE R1
           CALL "P73QI"
           TERMINATE R1
           CLOSE RPF LF
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P73QI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R1 PIC X VALUE "L".
       01 LF PIC X VALUE "M".
       PROCEDURE DIVISION.
       I-1.
           IF PAGE-COUNTER OF R1 = 1
               DISPLAY "I PC=1" ELSE DISPLAY "I PC WRONG".
           IF LINE-COUNTER OF R1 = 0
               DISPLAY "I LC=0" ELSE DISPLAY "I LC WRONG".
           IF LINAGE-COUNTER OF LF = 1
               DISPLAY "I LGC=1" ELSE DISPLAY "I LGC WRONG".
           DISPLAY "I R1=" R1
           DISPLAY "I LF=" LF
           EXIT PROGRAM.
       END PROGRAM P73QI.
       END PROGRAM P73QO.
      *>--- test
      *> id: g85_bf32_02
      *> rules: [1985-GR-X.1.3.8.2-2]
      *> accept: [85]
      *>---
      *> §1985:X.1.3.8.2 GR2 - when the set of names (GR1: the names
      *> defined in program B plus the global names of program A) and
      *> qualification identify only one object, it is the referenced
      *> object. F is defined in both programs: F OF GA identifies only
      *> A's global F, F OF GB only B's F. X is defined in both, but
      *> A's X is not global, so only B's X is in the set. GZ is defined
      *> only in A, globally. Line B fails if any reference resolves to
      *> the wrong object; line A fails if the stores B made through
      *> F OF GA and GZ did not reach A's items, or the store to B's X
      *> reached A's X.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3202.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GA GLOBAL.
           05  F   PIC X(4) VALUE "AAAA".
       01  X   PIC X(4) VALUE "AX".
       01  GZ  PIC X(4) VALUE "GZGZ" GLOBAL.
       PROCEDURE DIVISION.
       P1.
           CALL "BF32N02".
           DISPLAY "A F=" F OF GA " X=" X " GZ=" GZ.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BF32N02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GB.
           05  F   PIC X(4) VALUE "BBBB".
       01  X   PIC X(4) VALUE "BX".
       PROCEDURE DIVISION.
       N1.
           DISPLAY "B F-GA=" F OF GA " F-GB=" F OF GB " X=" X
               " GZ=" GZ.
           MOVE "ZZZZ" TO F OF GA.
           MOVE "QQ" TO X.
           MOVE "NEWZ" TO GZ.
           EXIT PROGRAM.
       END PROGRAM BF32N02.
       END PROGRAM G85BF3202.
      *>--- test
      *> id: pb5973-own-data-name-hides-global-report-85
      *> rules: [1985-GR-X.1.3.8.2-3]
      *> portable: unverified
      *>---
      *> kb/Work PB5973, PB5976 (the refusal names the hider).
      *> §1985:X.1.3.8 (cite.py: OK): "a program's reference to such a
      *> name, even when it is a different type of user-defined word,
      *> is to the object which that program describes rather than to
      *> the object, possessing the same name, described in another
      *> program"; §1985:X.1.3.8.2 GR3a (cite.py: OK): "If the name is
      *> declared in program B, the object in program B is the
      *> referenced object."
      *> The container declares RD R1 GLOBAL; the contained program
      *> declares its own 01 R1. There R1 names that data item, so
      *> INITIATE R1 names no report and is refused (COBOL1757). A
      *> compiler that resolves report-names apart from the other
      *> classes initiates the container's report.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P73RO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "p73r.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPF GLOBAL REPORT IS R1.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 0 GLOBAL.
       REPORT SECTION.
       RD R1 GLOBAL.
       01 DET TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC 9 SOURCE WS-N.
       PROCEDURE DIVISION.
       P-1.
           OPEN OUTPUT RPF
           CALL "P73RI"
           CLOSE RPF
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P73RI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R1 PIC X VALUE "L".
       PROCEDURE DIVISION.
       I-1.
           INITIATE R1
           EXIT PROGRAM.
       END PROGRAM P73RI.
       END PROGRAM P73RO.
      *>--- test
      *> id: pb5973-own-file-name-hides-global-report-85
      *> rules: [1985-GR-X.1.3.8.2-3]
      *> portable: unverified
      *>---
      *> kb/Work PB5973, PB5976 (the refusal names the hider).
      *> §1985:X.1.3.8 (cite.py: OK): "a program's reference to such a
      *> name, even when it is a different type of user-defined word,
      *> is to the object which that program describes rather than to
      *> the object, possessing the same name, described in another
      *> program"; §1985:X.1.3.8.2 GR3a (cite.py: OK): "If the name is
      *> declared in program B, the object in program B is the
      *> referenced object."
      *> The container declares RD R1 GLOBAL; the contained program
      *> declares its own file R1. There R1 names that file, so
      *> INITIATE R1 names no report and is refused (COBOL1757). A
      *> compiler that hides an inherited report only behind an own
      *> report initiates the container's report.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P73GO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "p73g.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPF GLOBAL REPORT IS R1.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 0 GLOBAL.
       REPORT SECTION.
       RD R1 GLOBAL.
       01 DET TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC 9 SOURCE WS-N.
       PROCEDURE DIVISION.
       P-1.
           OPEN OUTPUT RPF
           CALL "P73GI"
           CLOSE RPF
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P73GI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT R1 ASSIGN TO "p73g1.dat".
       DATA DIVISION.
       FILE SECTION.
       FD R1.
       01 R1-REC PIC X(3).
       PROCEDURE DIVISION.
       I-1.
           INITIATE R1
           EXIT PROGRAM.
       END PROGRAM P73GI.
       END PROGRAM P73GO.
      *>--- test
      *> id: pb5973-own-report-name-hides-global-condition-85
      *> rules: [1985-GR-X.1.3.8.2-3]
      *> portable: unverified
      *>---
      *> kb/Work PB5973.
      *> §1985:X.1.3.8 (cite.py: OK): "a program's reference to such a
      *> name, even when it is a different type of user-defined word,
      *> is to the object which that program describes rather than to
      *> the object, possessing the same name, described in another
      *> program"; §1985:X.1.3.8.2 GR3a (cite.py: OK): "If the name is
      *> declared in program B, the object in program B is the
      *> referenced object."
      *> The container declares a GLOBAL level-88 CR; the contained
      *> program declares its own RD CR. There CR names that report,
      *> so IF CR names no condition and is refused (COBOL1639). A
      *> compiler that ranks a condition-name only against the data
      *> classes tests the container's condition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P73CO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CV PIC 9 VALUE 1 GLOBAL.
          88 CR VALUE 1.
       PROCEDURE DIVISION.
       P-1.
           CALL "P73CI"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P73CI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "p73c.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPF REPORT IS CR.
       REPORT SECTION.
       RD CR.
       01 DET TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X VALUE "D".
       PROCEDURE DIVISION.
       I-1.
           IF CR DISPLAY "I CR TRUE" ELSE DISPLAY "I CR FALSE".
           EXIT PROGRAM.
       END PROGRAM P73CI.
       END PROGRAM P73CO.
      *>--- test
      *> id: pb5973-own-report-name-hides-global-data-85
      *> rules: [1985-GR-X.1.3.8.2-3]
      *> portable: unverified
      *>---
      *> kb/Work PB5973.
      *> §1985:X.1.3.8 (cite.py: OK): "a program's reference to such a
      *> name, even when it is a different type of user-defined word,
      *> is to the object which that program describes rather than to
      *> the object, possessing the same name, described in another
      *> program"; §1985:X.1.3.8.2 GR3a (cite.py: OK): "If the name is
      *> declared in program B, the object in program B is the
      *> referenced object."
      *> The container declares 01 XR GLOBAL; the contained program
      *> declares its own RD XR. There XR names that report, so MOVE
      *> "B" TO XR names no data item and is refused (COBOL1639). A
      *> compiler that resolves data-names apart from the report-names
      *> changes the container's item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P73DO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 XR PIC X VALUE "G" GLOBAL.
       PROCEDURE DIVISION.
       P-1.
           CALL "P73DI"
           DISPLAY "O XR=" XR
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P73DI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "p73d.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPF REPORT IS XR.
       REPORT SECTION.
       RD XR.
       01 DET TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X VALUE "D".
       PROCEDURE DIVISION.
       I-1.
           MOVE "B" TO XR
           EXIT PROGRAM.
       END PROGRAM P73DI.
       END PROGRAM P73DO.
      *>--- test
      *> id: pb5973-own-report-name-hides-global-file-85
      *> rules: [1985-GR-X.1.3.8.2-3]
      *> portable: unverified
      *>---
      *> kb/Work PB5973.
      *> §1985:X.1.3.8 (cite.py: OK): "a program's reference to such a
      *> name, even when it is a different type of user-defined word,
      *> is to the object which that program describes rather than to
      *> the object, possessing the same name, described in another
      *> program"; §1985:X.1.3.8.2 GR3a (cite.py: OK): "If the name is
      *> declared in program B, the object in program B is the
      *> referenced object."
      *> The container declares FD F GLOBAL; the contained program
      *> declares its own RD F. There F names that report, so OPEN
      *> OUTPUT F names no file and is refused (COBOL1639). A compiler
      *> that hides an inherited file only behind the data classes
      *> opens the container's file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P73HO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "p73h.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F GLOBAL.
       01 F-REC PIC X(3).
       PROCEDURE DIVISION.
       P-1.
           CALL "P73HI"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P73HI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "p73h.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPF REPORT IS F.
       REPORT SECTION.
       RD F.
       01 DET TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X VALUE "D".
       PROCEDURE DIVISION.
       I-1.
           OPEN OUTPUT F
           EXIT PROGRAM.
       END PROGRAM P73HI.
       END PROGRAM P73HO.
      *>--- test
      *> id: pb5973-own-report-name-hides-global-index-85
      *> rules: [1985-GR-X.1.3.8.2-3]
      *> portable: unverified
      *>---
      *> kb/Work PB5973.
      *> §1985:X.1.3.8 (cite.py: OK): "a program's reference to such a
      *> name, even when it is a different type of user-defined word,
      *> is to the object which that program describes rather than to
      *> the object, possessing the same name, described in another
      *> program"; §1985:X.1.3.8.2 GR3a (cite.py: OK): "If the name is
      *> declared in program B, the object in program B is the
      *> referenced object."
      *> The container declares a GLOBAL table INDEXED BY IX; the
      *> contained program declares its own RD IX. There IX names that
      *> report, so SET IX TO 2 names no index and is refused
      *> (COBOL1639). A compiler that ranks an index-name only against
      *> data-names and condition-names sets the container's index.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P73XO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T GLOBAL.
          05 E PIC X OCCURS 3 INDEXED BY IX.
       PROCEDURE DIVISION.
       P-1.
           CALL "P73XI"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P73XI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "p73x.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPF REPORT IS IX.
       REPORT SECTION.
       RD IX.
       01 DET TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X VALUE "D".
       PROCEDURE DIVISION.
       I-1.
           SET IX TO 2
           EXIT PROGRAM.
       END PROGRAM P73XI.
       END PROGRAM P73XO.
      *>--- test
      *> id: pb5976-own-data-name-hides-global-report-generate-85
      *> rules: [1985-GR-X.1.3.8.2-3]
      *> portable: unverified
      *>---
      *> kb/Work PB5976, review lead R1-2: GENERATE names the hider.
      *> §1985:X.1.3.8 (cite.py: OK): "a program's reference to such a
      *> name, even when it is a different type of user-defined word,
      *> is to the object which that program describes rather than to
      *> the object, possessing the same name, described in another
      *> program"; §1985:X.1.3.8.2 GR3a (cite.py: OK): "If the name is
      *> declared in program B, the object in program B is the
      *> referenced object."
      *> The container declares RD R1 GLOBAL; the contained program
      *> declares its own 01 R1. There R1 names that data item, so
      *> GENERATE R1 names neither a report nor a detail group and
      *> is refused; the message names the hiding data item.
      *> (INITIATE and TERMINATE have twins in this directory.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P76GO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "p76g.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPF GLOBAL REPORT IS R1.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 0 GLOBAL.
       REPORT SECTION.
       RD R1 GLOBAL.
       01 DET TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC 9 SOURCE WS-N.
       PROCEDURE DIVISION.
       P-1.
           OPEN OUTPUT RPF
           CALL "P76GI"
           CLOSE RPF
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P76GI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R1 PIC X VALUE "L".
       PROCEDURE DIVISION.
       I-1.
           GENERATE R1
           EXIT PROGRAM.
       END PROGRAM P76GI.
       END PROGRAM P76GO.
