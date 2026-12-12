      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb4279-copy-text-name-edge-hyphen
      *> rules: [GR-8.1.3.2-4]
      *> files: [PB4279H-.cpy]
      *> portable: unverified
      *>---
      *> kb/Work PB4279 - the hyphen twin of pb4279-copy-text-name-
      *>   edge-underscore. Text-name-1 is a system-name and so a COBOL
      *>   word (8.3.2.3.1; 8.3.2.1), and 8.3.2.1 says "The hyphen or
      *>   underscore shall not appear as the first or last character in
      *>   such words." PB4279H- ends in a hyphen. Expected: COBOL2773
      *>   at every edition. It fails if the COPY statement takes the
      *>   ill-formed word as a text-name silently.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4279H.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
           COPY PB4279H-.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY W-H
           STOP RUN.
      *>--- test
      *> id: pb4279-copy-text-name-edge-underscore
      *> rules: [GR-8.1.3.2-4]
      *> files: [PB4279U_.cpy]
      *> portable: unverified
      *>---
      *> kb/Work PB4279 - text-name-1 is a system-name (8.3.2.3.1
      *>   lists text-name) and so a COBOL word (8.3.2.1: "A COBOL word
      *>   is a character-string of not more than 63 characters that
      *>   forms ... a system-name"), and 8.3.2.1 bars its edges: "The
      *>   hyphen or underscore shall not appear as the first or last
      *>   character in such words." PB4279U_ ends in an underscore, so
      *>   it is refused here as it is in a data-name, although the
      *>   library text it names is present beside the test. Expected:
      *>   COBOL2773 at every edition (at 85 the underscore is also a
      *>   2002 introduction). It fails if the COPY statement takes the
      *>   ill-formed word as a text-name silently.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4279U.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
           COPY PB4279U_.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY W-U
           STOP RUN.
      *>--- test
      *> id: pb4420-dotted-capital-i-name-other-spelling-undefined
      *> rules: [GR-8.1.3.2-4]
      *> portable: unverified
      *>---
      *> kb/Work PB4420 - ISO 8.1.3.2 4) b): "An uppercase extended
      *> letter is treated as though it were folded to its corresponding
      *> lowercase extended letter, if any, in accordance with the case
      *> mapping described in Annex C" (cite.py --check: OK). CUSTOMER-
      *> İD names the item; CUSTOMER-ID is a different user-defined word
      *> (the pair (0130,0069) is not applied, see pb4420-dotted-
      *> capital-i-name-is-a-word-of-its-own), and no declaration gives
      *> it, so the reference identifies no resource (8.4.2.1: "In order
      *> to use a resource, a statement shall contain a reference that
      *> uniquely identifies that resource", cite.py --check: OK):
      *> COBOL1639. The control is that program. It fails when the fold
      *> maps U+0130 to i.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4420U.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CUSTOMER-İD PIC X(4) VALUE "DOTI".
       PROCEDURE DIVISION.
           DISPLAY CUSTOMER-ID.
           STOP RUN.
      *>--- test
      *> id: pb4420-kelvin-sign-name-is-a-word-of-its-own
      *> rules: [GR-8.1.3.2-4]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4420 (owner decision 2026-11-01, follow GnuCOBOL) -
      *> ISO 8.1.3.2 4) b): "An uppercase extended letter is treated as
      *> though it were folded to its corresponding lowercase extended
      *> letter, if any, in accordance with the case mapping described
      *> in Annex C" (cite.py --check: OK). Annex C.2 pairs U+212A
      *> KELVIN SIGN with the BASIC letter k, (212A,006B); k is no
      *> lowercase EXTENDED letter, so the fold does not apply the pair:
      *> WORK-KX and WORK-KX are two user-defined words, two items.
      *> (The Kelvin sign may stand inside a word at every edition from
      *> 2002; it is a special character of the 2002 Annex C.2.1, barred
      *> first and last by 8.1.2.1 GR4b, which is why it is medial here.)
      *> It fails when the fold maps U+212A to k.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4420K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WORK-KX PIC X(4) VALUE "KELV".
       01 WORK-KX PIC X(4) VALUE "BASK".
       PROCEDURE DIVISION.
           DISPLAY WORK-KX.
           DISPLAY WORK-KX.
           DISPLAY work-kx.
           GOBACK.
       END PROGRAM PB4420K.
      *>--- test
      *> id: pb4420-kelvin-sign-name-other-spelling-undefined
      *> rules: [GR-8.1.3.2-4]
      *> portable: unverified
      *>---
      *> kb/Work PB4420 - ISO 8.1.3.2 4) b): "An uppercase extended
      *> letter is treated as though it were folded to its corresponding
      *> lowercase extended letter, if any, in accordance with the case
      *> mapping described in Annex C" (cite.py --check: OK). WORK-K
      *> names the item; WORK-K is a different user-defined word (the
      *> pair (212A,006B) is not applied, see pb4420-kelvin-sign-name-
      *> is-a-word-of-its-own), and no declaration gives it, so the
      *> reference identifies no resource (8.4.2.1, cite.py --check:
      *> OK): COBOL1639. The control is that program. It fails when the
      *> fold maps U+212A to k.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4420V.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WORK-K PIC X(4) VALUE "KELV".
       PROCEDURE DIVISION.
           DISPLAY WORK-K.
           STOP RUN.
      *>--- test
      *> id: pb4420-kelvin-spelled-key-is-a-user-word
      *> rules: [GR-8.1.3.2-4]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4420 (it was kb/Work PB1965's refusal COBOL0901) -
      *> ISO 8.1.3.2 4) b): "An uppercase extended letter is treated as
      *> though it were folded to its corresponding lowercase extended
      *> letter, if any, in accordance with the case mapping described
      *> in Annex C" (cite.py --check: OK). KEY, the Kelvin sign for its
      *> first letter (permitted first from 2023, Annex E.3.3 item 4),
      *> is not folded to the reserved word KEY (8.9): the pair
      *> (212A,006B) is not applied, so the data-name is a user-defined
      *> word that 8.3.2.1 1) does not forbid. It fails when the fold
      *> maps U+212A to k.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4420Q.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 KEY PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY KEY.
           GOBACK.
       END PROGRAM PB4420Q.
      *>--- test
      *> id: pb4420-reserved-word-spelled-with-dotted-capital-i-is-a-user-word
      *> rules: [GR-8.1.3.2-4]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4420 (it was kb/Work PB4240's refusal COBOL0901) -
      *> ISO 8.1.3.2 4) b): "An uppercase extended letter is treated as
      *> though it were folded to its corresponding lowercase extended
      *> letter, if any, in accordance with the case mapping described
      *> in Annex C" (cite.py --check: OK). DİSPLAY is not folded to the
      *> reserved word DISPLAY (8.9): the pair (0130,0069) is not
      *> applied, so the data-name is a user-defined word that 8.3.2.1
      *> 1) ("Reserved words shall not be used as user-defined words or
      *> system-names", cite.py --check: OK) does not forbid. It fails
      *> when the fold maps U+0130 to i.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4420D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DİSPLAY PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY DİSPLAY.
           GOBACK.
       END PROGRAM PB4420D.
      *>--- test
      *> id: pb4420-dotted-capital-i-name-is-a-word-of-its-own
      *> rules: [GR-8.1.3.2-4, DOC-A.1-20]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4420 (owner decision 2026-11-01, follow GnuCOBOL) -
      *> ISO 8.1.3.2 4) b): "An uppercase extended letter is treated as
      *> though it were folded to its corresponding lowercase extended
      *> letter, if any, in accordance with the case mapping described
      *> in Annex C" (cite.py --check: OK). Annex C.2 pairs U+0130 LATIN
      *> CAPITAL LETTER I WITH DOT ABOVE with the BASIC letter i,
      *> (0130,0069); i is no lowercase EXTENDED letter, so the fold
      *> does not apply the pair: CUSTOMER-İD and CUSTOMER-ID are two
      *> user-defined words, two items. A basic letter still folds to
      *> its lowercase (8.1.3.2 3): customer-id is CUSTOMER-ID). It
      *> fails when the fold maps U+0130 to i: the two declarations
      *> become one name and every reference is ambiguous.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4420A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CUSTOMER-İD PIC X(4) VALUE "DOTI".
       01 CUSTOMER-ID PIC X(4) VALUE "BASI".
       PROCEDURE DIVISION.
           DISPLAY CUSTOMER-İD.
           DISPLAY CUSTOMER-ID.
           DISPLAY customer-id.
           GOBACK.
       END PROGRAM PB4420A.
      *>--- test
      *> id: pb4420-filler-spelled-with-dotted-capital-i-is-a-constant-name
      *> rules: [GR-8.1.3.2-4, FMT-13.10.2]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4420 - ISO 8.1.3.2 4) b): "An uppercase extended
      *> letter is treated as though it were folded to its corresponding
      *> lowercase extended letter, if any, in accordance with the case
      *> mapping described in Annex C" (cite.py --check: OK). FİLLER is
      *> not the reserved word FILLER (8.9) and is not folded to it, so
      *> it is a user-defined word that names the constant (13.10.2
      *> requires a constant-name-1, cite.py --check: OK); the constant-
      *> entry funnel (DataBinder.DeclareConstant) used to compare the
      *> name with FILLER through the fold, took the entry for an
      *> unnamed one and refused it (COBOL1547). It fails when that
      *> comparison folds U+0130.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4420F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FİLLER CONSTANT AS 5.
       PROCEDURE DIVISION.
           DISPLAY FİLLER.
           GOBACK.
       END PROGRAM PB4420F.
      *>--- test
      *> id: pb4420-line-counter-spelled-with-dotted-capital-i-is-a-user-word
      *> rules: [GR-8.1.3.2-4, SR-8.4.2.3.3-8]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4420 - ISO 8.1.3.2 4) b): "An uppercase extended
      *> letter is treated as though it were folded to its corresponding
      *> lowercase extended letter, if any, in accordance with the case
      *> mapping described in Annex C" (cite.py --check: OK). LİNE-
      *> COUNTER is not the LINE-COUNTER register, so it is an ordinary
      *> user-defined data-name, and 8.4.2.3.3 SR8 ("In the report
      *> section, neither a sum counter nor the LINE-COUNTER and PAGE-
      *> COUNTER identifiers may be used as a subscript", cite.py
      *> --check: OK) does not bar it as a subscript.
      *> DataBinder.IsReportSubscriptCounter used to compare the word
      *> with LINE-COUNTER through the fold and refused it (COBOL2751).
      *> It fails when that comparison folds U+0130.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4420L.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "PB4420L.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  LİNE-COUNTER PIC 9 VALUE 1.
       01  TB.
           05  TE PIC 9 OCCURS 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 5 PIC 9 SOURCE TE(LİNE-COUNTER).
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           DISPLAY "OK"
           GOBACK.
       END PROGRAM PB4420L.
      *>--- test
      *> id: pb4420-named-intrinsic-name-spelled-with-dotted-capital-i-is-a-user-word
      *> rules: [SR-12.3.8.3-12, GR-8.1.3.2-4]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4420 (it was kb/Work PB4240's refusal COBOL1649) -
      *> ISO 8.1.3.2 4) b): "An uppercase extended letter is treated as
      *> though it were folded to its corresponding lowercase extended
      *> letter, if any, in accordance with the case mapping described
      *> in Annex C" (cite.py --check: OK). The data-name İNTEGER is not
      *> folded to INTEGER, so FUNCTION INTEGER INTRINSIC, which
      *> identifies INTEGER, does not reach it: 8.3.2.1 5) and 12.3.8.3
      *> SR12 (cite.py --check: OK) forbid that function name only. It
      *> fails when the declaration screen folds U+0130.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4420Z.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION INTEGER INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 İNTEGER PIC 9 VALUE 7.
       PROCEDURE DIVISION.
           DISPLAY İNTEGER.
           GOBACK.
       END PROGRAM PB4420Z.
      *>--- test
      *> id: pb4420-all-intrinsic-name-spelled-with-dotted-capital-i-is-a-user-word
      *> rules: [SR-12.3.8.3-13, GR-8.1.3.2-4]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4420 (it was kb/Work PB4240's refusal COBOL1649) -
      *> ISO 8.1.3.2 4) b): "An uppercase extended letter is treated as
      *> though it were folded to its corresponding lowercase extended
      *> letter, if any, in accordance with the case mapping described
      *> in Annex C" (cite.py --check: OK). The data-name İNTEGER is not
      *> folded to INTEGER, so FUNCTION ALL INTRINSIC, which identifies
      *> every function name, does not reach it: 8.3.2.1 5) and 12.3.8.3
      *> SR13 (cite.py --check: OK) forbid the intrinsic function names
      *> only. It fails when the declaration screen folds U+0130.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4420Y.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION ALL INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 İNTEGER PIC 9 VALUE 7.
       PROCEDURE DIVISION.
           DISPLAY İNTEGER.
           GOBACK.
       END PROGRAM PB4420Y.
