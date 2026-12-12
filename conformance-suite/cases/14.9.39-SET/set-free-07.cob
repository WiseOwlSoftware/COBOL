*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb64t1-locale-name-undeclared
*> rules: [SR-14.9.39.3-26]
*> portable: unverified
*>---
      *> ISO 14.9.39.3 SR26: "Locale-name-1 shall be specified in the LOCALE clause of the SPECIAL-NAMES paragraph."
      *> FR is neither a declared locale-name nor a data item - the ONE undeclared-locale-name diagnostic, naming the
      *> citing site: COBOL1664 (kb/Work PB64 T1; DESIGN-locale-facility 7 rule a).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB64T1UND.
       PROCEDURE DIVISION.
           SET LOCALE LC_COLLATE TO FR.
           STOP RUN.
*>--- test
*> id: pb64t1-set-locale-pointer-sr27
*> rules: [SR-14.9.39.3-27]
*> portable: unverified
*>---
      *> ISO 14.9.39.3 SR27: "Identifier-10 shall reference an elementary data item of category data-pointer." The TO
      *> operand of SET LOCALE (Format 11) is a locale-name, USER-DEFAULT, SYSTEM-DEFAULT, or a data-pointer holding a
      *> saved locale (14.9.39.4 GR23a / GR21) - WS-N is a numeric item, neither. COBOL1668 (kb/Work PB64 T1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB64T1SR27.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(4).
       PROCEDURE DIVISION.
           SET LOCALE LC_ALL TO WS-N.
           STOP RUN.
*>--- test
*> id: pb64t1-set-locale-pointer-sr28
*> rules: [SR-14.9.39.3-28]
*> portable: unverified
*>---
      *> ISO 14.9.39.3 SR28: "Identifier-11 shall reference an elementary data item of category data-pointer." The
      *> save-locale form (Format 12) places a saved-locale HANDLE into the pointer (14.9.39.4 GR26; DESIGN-locale-facility
      *> L4) - an alphanumeric receiver cannot hold it. COBOL1668 (kb/Work PB64 T1; this fixture was PB92's
      *> documented-non-support refusal of the whole format, COBOL1518, until T1 implemented it).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB64T1SR28.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-L PIC X(20).
       PROCEDURE DIVISION.
           SET WS-L TO LOCALE LC_ALL.
           STOP RUN.
*>--- test
*> id: pb3225-set-capacity-register-first-index-down-by
*> rules: [SR-14.9.39.3-29]
*> portable: unverified
*>---
      *> ISO §2023:14.9.39.2 Format 14 - `SET data-name-2 { TO | UP BY | DOWN BY } ...` prints ONE receiving operand and no
      *> ellipsis, and §2023:14.9.39.3 SR29 makes it a CAPACITY register:
      *>   "Data-name-2 shall reference a data item defined in the CAPACITY phrase of a dynamic-capacity-table format
      *>   OCCURS clause."   cite.py: OK  §2023:14.9.39.3 SR29  (Syntax rules)
      *> WS-CAP is a CAPACITY register but IX, written second, is an index-name that SR29 does not admit.
      *> No printed SET format admits the list, in EITHER order of its operands (kb/Work PB3225): the statement is
      *> refused with COBOL2112 (no-format-admits-receiver). It used to be refused only when the register was
      *> written first; written second it compiled with a not-implemented warning and aborted the run unit after
      *> displaying START. OCCURS DYNAMIC and Format 14 are COBOL-2014 introductions, so below 2014 the OCCURS
      *> clause itself takes the edition-band code and SR29 is not the subject.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3225N4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TAB.
          05 WS-E PIC 9 OCCURS DYNAMIC CAPACITY IN WS-CAP FROM 2 TO 10.
       01 WS-TAB2.
          05 WS-E2 PIC 9 OCCURS DYNAMIC CAPACITY IN WS-CAP2 FROM 2 TO 10.
       01 WS-N PIC 9(4).
       01 WS-T3.
          05 WS-E3 PIC 9 OCCURS 5 INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "START"
           SET WS-CAP IX DOWN BY 1
           DISPLAY "END"
           STOP RUN.
       END PROGRAM PB3225N4.
*>--- test
*> id: pb3225-set-capacity-register-first-integer
*> rules: [SR-14.9.39.3-29]
*> portable: unverified
*>---
      *> ISO §2023:14.9.39.2 Format 14 - `SET data-name-2 { TO | UP BY | DOWN BY } ...` prints ONE receiving operand and no
      *> ellipsis, and §2023:14.9.39.3 SR29 makes it a CAPACITY register:
      *>   "Data-name-2 shall reference a data item defined in the CAPACITY phrase of a dynamic-capacity-table format
      *>   OCCURS clause."   cite.py: OK  §2023:14.9.39.3 SR29  (Syntax rules)
      *> WS-CAP is a CAPACITY register but WS-N, written second, is an ordinary integer data item that SR29
      *> does not admit.
      *> No printed SET format admits the list, in EITHER order of its operands (kb/Work PB3225): the statement is
      *> refused with COBOL2112 (no-format-admits-receiver). It used to be refused only when the register was
      *> written first; written second it compiled with a not-implemented warning and aborted the run unit after
      *> displaying START. OCCURS DYNAMIC and Format 14 are COBOL-2014 introductions, so below 2014 the OCCURS
      *> clause itself takes the edition-band code and SR29 is not the subject.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3225N3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TAB.
          05 WS-E PIC 9 OCCURS DYNAMIC CAPACITY IN WS-CAP FROM 2 TO 10.
       01 WS-TAB2.
          05 WS-E2 PIC 9 OCCURS DYNAMIC CAPACITY IN WS-CAP2 FROM 2 TO 10.
       01 WS-N PIC 9(4).
       01 WS-T3.
          05 WS-E3 PIC 9 OCCURS 5 INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "START"
           SET WS-CAP WS-N TO 5
           DISPLAY "END"
           STOP RUN.
       END PROGRAM PB3225N3.
*>--- test
*> id: pb3225-set-capacity-register-second-index-up-by
*> rules: [SR-14.9.39.3-29]
*> portable: unverified
*>---
      *> ISO §2023:14.9.39.2 Format 14 - `SET data-name-2 { TO | UP BY | DOWN BY } ...` prints ONE receiving operand and no
      *> ellipsis, and §2023:14.9.39.3 SR29 makes it a CAPACITY register:
      *>   "Data-name-2 shall reference a data item defined in the CAPACITY phrase of a dynamic-capacity-table format
      *>   OCCURS clause."   cite.py: OK  §2023:14.9.39.3 SR29  (Syntax rules)
      *> WS-CAP is a CAPACITY register but IX, written first, is an index-name that SR29 does not admit.
      *> No printed SET format admits the list, in EITHER order of its operands (kb/Work PB3225): the statement is
      *> refused with COBOL2112 (no-format-admits-receiver). It used to be refused only when the register was
      *> written first; written second it compiled with a not-implemented warning and aborted the run unit after
      *> displaying START. OCCURS DYNAMIC and Format 14 are COBOL-2014 introductions, so below 2014 the OCCURS
      *> clause itself takes the edition-band code and SR29 is not the subject.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3225N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TAB.
          05 WS-E PIC 9 OCCURS DYNAMIC CAPACITY IN WS-CAP FROM 2 TO 10.
       01 WS-TAB2.
          05 WS-E2 PIC 9 OCCURS DYNAMIC CAPACITY IN WS-CAP2 FROM 2 TO 10.
       01 WS-N PIC 9(4).
       01 WS-T3.
          05 WS-E3 PIC 9 OCCURS 5 INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "START"
           SET IX WS-CAP UP BY 1
           DISPLAY "END"
           STOP RUN.
       END PROGRAM PB3225N2.
*>--- test
*> id: pb3225-set-capacity-register-second-integer
*> rules: [SR-14.9.39.3-29]
*> portable: unverified
*>---
      *> ISO §2023:14.9.39.2 Format 14 - `SET data-name-2 { TO | UP BY | DOWN BY } ...` prints ONE receiving operand and no
      *> ellipsis, and §2023:14.9.39.3 SR29 makes it a CAPACITY register:
      *>   "Data-name-2 shall reference a data item defined in the CAPACITY phrase of a dynamic-capacity-table format
      *>   OCCURS clause."   cite.py: OK  §2023:14.9.39.3 SR29  (Syntax rules)
      *> WS-CAP is a CAPACITY register but WS-N, written first, is an ordinary integer data item that SR29
      *> does not admit.
      *> No printed SET format admits the list, in EITHER order of its operands (kb/Work PB3225): the statement is
      *> refused with COBOL2112 (no-format-admits-receiver). It used to be refused only when the register was
      *> written first; written second it compiled with a not-implemented warning and aborted the run unit after
      *> displaying START. OCCURS DYNAMIC and Format 14 are COBOL-2014 introductions, so below 2014 the OCCURS
      *> clause itself takes the edition-band code and SR29 is not the subject.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3225N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TAB.
          05 WS-E PIC 9 OCCURS DYNAMIC CAPACITY IN WS-CAP FROM 2 TO 10.
       01 WS-TAB2.
          05 WS-E2 PIC 9 OCCURS DYNAMIC CAPACITY IN WS-CAP2 FROM 2 TO 10.
       01 WS-N PIC 9(4).
       01 WS-T3.
          05 WS-E3 PIC 9 OCCURS 5 INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "START"
           SET WS-N WS-CAP TO 5
           DISPLAY "END"
           STOP RUN.
       END PROGRAM PB3225N1.
*>--- test
*> id: pb3225-set-capacity-two-registers
*> rules: [SR-14.9.39.3-29]
*> portable: unverified
*>---
      *> ISO §2023:14.9.39.2 Format 14 - `SET data-name-2 { TO | UP BY | DOWN BY } ...` prints ONE receiving operand and no
      *> ellipsis, and §2023:14.9.39.3 SR29 makes it a CAPACITY register:
      *>   "Data-name-2 shall reference a data item defined in the CAPACITY phrase of a dynamic-capacity-table format
      *>   OCCURS clause."   cite.py: OK  §2023:14.9.39.3 SR29  (Syntax rules)
      *> Both operands are CAPACITY registers, so SR29 admits each, but the format prints data-name-2 once:
      *> two receiving operands are no Format 14.
      *> No printed SET format admits the list, in EITHER order of its operands (kb/Work PB3225): the statement is
      *> refused with COBOL2112 (no-format-admits-receiver). It used to be refused only when the register was
      *> written first; written second it compiled with a not-implemented warning and aborted the run unit after
      *> displaying START. OCCURS DYNAMIC and Format 14 are COBOL-2014 introductions, so below 2014 the OCCURS
      *> clause itself takes the edition-band code and SR29 is not the subject.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3225N5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TAB.
          05 WS-E PIC 9 OCCURS DYNAMIC CAPACITY IN WS-CAP FROM 2 TO 10.
       01 WS-TAB2.
          05 WS-E2 PIC 9 OCCURS DYNAMIC CAPACITY IN WS-CAP2 FROM 2 TO 10.
       01 WS-N PIC 9(4).
       01 WS-T3.
          05 WS-E3 PIC 9 OCCURS 5 INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "START"
           SET WS-CAP WS-CAP2 TO 5
           DISPLAY "END"
           STOP RUN.
       END PROGRAM PB3225N5.
*>--- test
*> id: pb457-capacity-register-bad-qualifier
*> rules: [SR-14.9.39.3-29]
*> portable: unverified
*>---
      *> kb/Work PB457 - ISO 13.18.38.3 SR30 with ISO 8.4.2.2.3 SR4. Qualification of a CAPACITY register is
      *> PERMITTED (8.4.2.2.3 SR2 - "A name may be qualified even though it does not need qualification") and
      *> SR30 says where the register sits, so OTHER-G - which is not in WS-CAP's hierarchy - is not a legal
      *> qualifier: SR4 requires qualifiers "in the order of successively more inclusive levels in the
      *> hierarchy". Contrast conformance-suite/cases/14.9.39-SET/pb457_capacity_register_qualified.cob, the positive half.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB457-CAP-QBAD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OTHER-G.
          05 OG-E  PIC X(3).
       01 WS-TABLE.
          05 WS-E PIC 9(3) OCCURS DYNAMIC CAPACITY IN WS-CAP FROM 2 TO 10.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET WS-CAP OF OTHER-G TO 7.
           STOP RUN.
*>--- test
*> id: pb457-capacity-register-subscripted
*> rules: [SR-14.9.39.3-29]
*> portable: unverified
*>---
      *> kb/Work PB457 - ISO 13.18.38.3 SR31, "Data-name-3 shall not be subscripted." The compiler used to
      *> refuse this with COBOL1639 "'C2(2)' is not defined", which is false: SR30's first sentence makes
      *> C2 a declared name of the source element. The REJECTION was right; only the reason was wrong.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB457-CAP-SUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T0.
          05 IN-E PIC 9(3) OCCURS DYNAMIC CAPACITY IN C2 FROM 1 TO 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET C2 (2) TO 4.
           STOP RUN.
*>--- test
*> id: pb457_capacity_register_qualified
*> rules: [SR-14.9.39.3-29]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB457 - a QUALIFIED reference to an OCCURS DYNAMIC CAPACITY register.
      *> ISO 13.18.38.3 SR30: "Data-name-3 shall not be defined elsewhere in the source element. If qualifiers
      *> are required for uniqueness, it shall be treated as though implicitly defined at the same level as the
      *> entry containing the OCCURS clause" - so WS-CAP stands beside WS-E and WS-TABLE qualifies it.
      *> ISO 8.4.2.2.3 SR2: "A name may be qualified even though it does not need qualification" - both the OF
      *> and the IN spelling (8.4.2.2.2 Format 1) are legal on a name that is already unique.
      *> Expected values are DERIVED, not measured:
      *>   INIT  - 8.5.1.9.1 "may be initialized explicitly in the FROM phrase" + 13.18.38.4 GR16
      *>           ("integer-4 is the minimum capacity") => 2.
      *>   TO    - 14.9.39.4 GR30a: the new capacity is arithmetic-expression-4 => 7.
      *>   UP    - GR30b: 7 + 2 => 9.
      *>   DOWN  - GR30c: 9 - 8 => 1, and "If the new capacity of the table is less than the minimum capacity
      *>           defined in the corresponding OCCURS clause, the new capacity of the table shall be the
      *>           minimum capacity" => 2.
      *>   SUM   - the register is a sending arithmetic operand (13.18.38.4 GR15, "a numeric data item that
      *>           contains the current capacity of the associated table"): 2 + 1 => 3.
      *>   COND  - the same value in a relation condition => YES.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB457-CAP-QUAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ED       PIC ZZ9.
       01 WS-TABLE.
          05 WS-E PIC 9(3) OCCURS DYNAMIC CAPACITY IN WS-CAP FROM 2 TO 10.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE WS-CAP OF WS-TABLE TO ED.
           DISPLAY "INIT=[" ED "]".
           SET WS-CAP IN WS-TABLE TO 7.
           MOVE WS-CAP IN WS-TABLE TO ED.
           DISPLAY "TO=[" ED "]".
           SET WS-CAP OF WS-TABLE UP BY 2.
           MOVE WS-CAP OF WS-TABLE TO ED.
           DISPLAY "UP=[" ED "]".
           SET WS-CAP OF WS-TABLE DOWN BY 8.
           MOVE WS-CAP OF WS-TABLE TO ED.
           DISPLAY "DOWN=[" ED "]".
           COMPUTE ED = WS-CAP OF WS-TABLE + 1.
           DISPLAY "SUM=[" ED "]".
           IF WS-CAP OF WS-TABLE = 2
              DISPLAY "COND=YES"
           ELSE
              DISPLAY "COND=NO"
           END-IF.
           GOBACK.
END PROGRAM PB457-CAP-QUAL.
*>--- test
*> id: dyn_capacity_set
*> rules: [SR-14.9.39.3-29, SR-14.9.39.3-30, GR-14.9.39.4-30]
*> accept: [2014]
*> portable: unverified
*>---
      *> OCCURS DYNAMIC SET Format 14 (increment 2, D9; ISO 14.9.39 GR29): the CAPACITY register is set / raised /
      *> lowered. Lowering below the FROM minimum clamps to it (8.5.1.9.4). FROM 2: INIT 2 -> TO 7 -> UP BY 2 = 9 ->
      *> DOWN BY 3 = 6 -> DOWN BY 100 clamps to the minimum 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYN-CAP-SET.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ED       PIC ZZ9.
       01 WS-TABLE.
          05 WS-E PIC 9(3) OCCURS DYNAMIC CAPACITY IN WS-CAP FROM 2 TO 10.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE WS-CAP TO ED.
           DISPLAY "INIT=[" ED "]".
           SET WS-CAP TO 7.
           MOVE WS-CAP TO ED.
           DISPLAY "TO=[" ED "]".
           SET WS-CAP UP BY 2.
           MOVE WS-CAP TO ED.
           DISPLAY "UP=[" ED "]".
           SET WS-CAP DOWN BY 3.
           MOVE WS-CAP TO ED.
           DISPLAY "DOWN=[" ED "]".
           SET WS-CAP DOWN BY 100.
           MOVE WS-CAP TO ED.
           DISPLAY "CLAMP=[" ED "]".
           GOBACK.
END PROGRAM DYN-CAP-SET.
