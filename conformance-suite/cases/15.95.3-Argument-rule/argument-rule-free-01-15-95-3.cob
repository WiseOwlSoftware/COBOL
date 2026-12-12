*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: l1-test-numval-f-alphabetic-item
*> rules: [AR-15.95.3-1]
*> portable: unverified
*>---
*> kb/Work PB5615: at --std 2002 §2002:8.5.2.1 lets an alphabetic item stand wherever an elementary alphanumeric one is permitted as an operand, so this source is refused at 2014 and 2023 only (the 2002 twins are the pb5615-* cases).
      *> ISO §2023:15.95.3 AR1 — "Argument-1 shall be an alphanumeric or national literal or a data item of class
      *> alphanumeric or national."
      *> (cite.py --check 15.95.3 "Argument-1 shall be an alphanumeric or national literal or a data item of
      *> class alphanumeric or national" -> OK, §2023:15.95.3 rule 1.)
      *>
      *> CLASS ALPHABETIC IS A CLASS r1 DOES NOT NAME, and the standard treats it as distinct rather than as
      *> a shade of alphanumeric: §2023:8.5.2.1 Table 2 carries its own "Alphabetic | Alphabetic" row, and
      *> §2023:15.96.3 AR1 (TRIM) shows the drafters writing "class alphabetic, alphanumeric, or national" when
      *> they mean to include it — §2023:15.95.3 AR1 does not. A PIC A(n) item is category alphabetic and
      *> therefore class alphabetic, so it is not "a data item of class alphanumeric or national".
      *>
      *> ⛔ THIS WAS AN UNENFORCEABLE EXCLUSION, NOT A FORGOTTEN ONE, AND THAT IS WHY THE FIXTURE MATTERS.
      *> PicCategory folds PIC A into Alphanumeric because both carriers are one string, so the screen had
      *> no vocabulary for the distinction: CobolClass had no Alphabetic member, ClassOfCategory answered
      *> Alphanumeric for a PIC A item, and this reference bound clean and ran. kb/Work PB124 wave 5 gave the
      *> class its member and routed a PIC A item to it through PicInfo.IsAlphabetic — the datum MoveTable16
      *> and INITIALIZE's §2023:14.9.20.4 GR5c category matching had been reading all along.
      *>
      *> THE ADMIT SIDE IS conformance:cases/15.95.3-Argument-rule/l1_test_numval_f_class_screen, which requires a value from a
      *> numeric-edited item and from a group item. Both are class alphanumeric by Table 2, so a screen that
      *> closed this hole by narrowing to CATEGORY alphanumeric would turn this fixture green and that one
      *> red — the pair is the measurement, neither half alone.
      *> Expected: COBOL1627, the intrinsic-argument-class diagnostic.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGL1TNVFA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WA PIC A(6) VALUE "ABCDEF".
       01 R  PIC S9(9).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION TEST-NUMVAL-F(WA).
           DISPLAY R.
           STOP RUN.
       END PROGRAM NEGL1TNVFA.
*>--- test
*> id: l1-test-numval-f-numeric-item
*> rules: [AR-15.95.3-1]
*> portable: unverified
*>---
      *> ISO §2023:15.95.3 AR1 — "Argument-1 shall be an alphanumeric or national literal or a data item of class
      *> alphanumeric or national."
      *> (cite.py --check 15.95.3 "Argument-1 shall be an alphanumeric or national literal or a data item of
      *> class alphanumeric or national" -> OK, §2023:15.95.3 rule 1.)
      *>
      *> THE OTHER EXCLUSION: CLASS NUMERIC. §2023:8.5.2.1 Table 2 gives category numeric the class NUMERIC, so a
      *> PIC 9(n) item is neither of the two classes r1 admits. The exclusion is not decorative for THIS
      *> function: TEST-NUMVAL-F exists to report whether a CHARACTER STRING conforms to §2023:15.69.3 AR1's
      *> content format, and a numeric item's content is a value with a usage, not a string a program can
      *> have got wrong — which is why the rule takes a literal or a string-classed item and nothing else.
      *>
      *> ⚠ IT IS NOT THE NUMERIC-EDITED CASE. §2023:8.5.2.1 Table 2 puts category numeric-edited with usage
      *> display in class ALPHANUMERIC, so a PIC ZZ9.99 argument IS admitted and
      *> conformance:cases/15.95.3-Argument-rule/l1_test_numval_f_class_screen requires it to return a value. A screen that read
      *> "looks numeric" instead of the Table 2 class column would reject both, and the two fixtures
      *> together are what separates them.
      *> Expected: COBOL1627, the intrinsic-argument-class diagnostic.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGL1TNVFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W9 PIC 9(6) VALUE 123456.
       01 R  PIC S9(9).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION TEST-NUMVAL-F(W9).
           DISPLAY R.
           STOP RUN.
       END PROGRAM NEGL1TNVFN.
*>--- test
*> id: l1_test_numval_f_class_screen
*> rules: [AR-15.95.3-1]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:15.95.3 AR1 — TEST-NUMVAL-F's argument-1 class screen, the ADMIT side.
      *> "Argument-1 shall be an alphanumeric or national literal or a data item of class alphanumeric or
      *> national."
      *> (cite.py --check 15.95.3 "Argument-1 shall be an alphanumeric or national literal or a data item of
      *> class alphanumeric or national" -> OK, §2023:15.95.3 rule 1.)
      *>
      *> THE RULE NAMES A CLASS, AND §2023:8.5.2.1 TABLE 2 IS WHAT SAYS WHICH CATEGORIES REACH IT. Class
      *> ALPHANUMERIC covers categories alphanumeric, alphanumeric-edited and — the row easiest to read the
      *> wrong way — NUMERIC-EDITED with usage display. Class NATIONAL covers national and national-edited.
      *> A GROUP item takes its class from its own kind (§2023:8.5.2.1): an alphanumeric group (GRP below: no
      *> GROUP-USAGE clause, not strongly typed, §2023:13.18.29.4 GR3) has class alphanumeric, a bit group
      *> boolean, a national group national. Class ALPHABETIC is a
      *> DISTINCT class with its own Table 2 row ("Alphabetic | Alphabetic") and r1 does not name it, which
      *> is the reject side: conformance:cases/15.95.3-Argument-rule/l1-test-numval-f-alphabetic-item. Class NUMERIC is the
      *> other exclusion: conformance:cases/15.95.3-Argument-rule/l1-test-numval-f-numeric-item.
      *>
      *> ⛔ WHY THE ADMIT SIDE IS A FIXTURE OF ITS OWN. The compiler could not express class ALPHABETIC at
      *> all until kb/Work PB124 wave 5 — PicCategory folds PIC A into Alphanumeric for storage — so this
      *> rule's exclusion was unenforced and a PIC A(n) argument bound clean. Narrowing the admissible set
      *> to close that hole is exactly the change that can go one step too far: numeric-edited is the
      *> category Table 2 FOLDS INTO class alphanumeric, so a screen rewritten on categories rather than on
      *> the class column would reject the EDIT line below, and a screen that dropped the group arm would
      *> reject GRP. Both would be over-rejections of conforming source, invisible from the two negatives.
      *>
      *> Hand-derived from §2023:15.95.4: the returned value is 0 when argument-1 conforms to the §2023:15.69.3 AR1
      *> content format, and §2023:15.69.3 AR5 makes leading and trailing spaces ignorable. Every probe below
      *> carries a conforming content, so each answers 0 — the observable that says the reference both BOUND
      *> and EVALUATED, where a rejected argument would not compile at all.
      *>   LIT   an alphanumeric literal, r1's first alternative.
      *>   PICX  PIC X(10) holding " 12.5" — category alphanumeric, class alphanumeric.
      *>   EDIT  PIC ZZ9.99 after MOVE 12.34, so its content is " 12.34" — category NUMERIC-EDITED, which
      *>         Table 2 puts in class ALPHANUMERIC. r1 reaches it through the class, not the category.
      *>   NAT   PIC N(8) USAGE NATIONAL holding "1.5E+3" — class national, r1's other admitted class.
      *>   GRP   a group item whose two children spell "1.5E+3" — a data item of class alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1TNVFCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WX  PIC X(10) VALUE " 12.5".
       01 WE  PIC ZZ9.99.
       01 WN  PIC N(8) USAGE NATIONAL.
       01 GRP.
          05 G1 PIC X(3) VALUE "1.5".
          05 G2 PIC X(3) VALUE "E+3".
       01 R   PIC S9(9).
       PROCEDURE DIVISION.
       MAIN.
           MOVE 12.34 TO WE
           MOVE "1.5E+3" TO WN
           COMPUTE R = FUNCTION TEST-NUMVAL-F("1.5E+3")
           IF R = 0 DISPLAY "LIT OK" ELSE DISPLAY "LIT BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F(WX)
           IF R = 0 DISPLAY "PICX OK" ELSE DISPLAY "PICX BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F(WE)
           IF R = 0 DISPLAY "EDIT OK" ELSE DISPLAY "EDIT BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F(WN)
           IF R = 0 DISPLAY "NAT OK" ELSE DISPLAY "NAT BAD " R END-IF
           COMPUTE R = FUNCTION TEST-NUMVAL-F(GRP)
           IF R = 0 DISPLAY "GRP OK" ELSE DISPLAY "GRP BAD " R END-IF
           GOBACK.
       END PROGRAM L1TNVFCLS.
