*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1226-report-section-constant-below-2002
*> rules: [FMT-13.8.2]
*> portable: unverified
*>---
      *> kb/Work PB1226 - the constant entry (13.10) is a COBOL-2002 introduction
      *> (the constant-entry-2002 construct), and 13.8.2 admits it in the REPORT
      *> SECTION only where the edition has it. Below 2002 the same entry that
      *> compiles at 2002+ is
      *> rejected by the edition gate (COBOL0900), the one gate the
      *> data-division constant entry already takes: a report-section constant
      *> rides the SAME constantEntryBody rule, so it gets the SAME gate.
      *>   cite.py: OK  13.8.2  (General format)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1226N3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "PB1226N3.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPF REPORT IS RP.
       REPORT SECTION.
       RD  RP PAGE LIMIT IS 10 LINES.
       01  KC CONSTANT AS 4.
       01  DL TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC 9 VALUE 4.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: l1m8-report-section-in-interface
*> rules: [SR-13.8.3-1]
*> portable: unverified
*>---
      *> ISO §2023:13.8.3 SR1 — a REPORT SECTION within an INTERFACE definition
      *> Rule: "The report section shall not be specified within an
      *>   interface definition."
      *>   cite.py: OK  §2023:13.8.3 SR1  (Syntax rule)
      *> The interface-definition general format (§2023:10.6.1) has NO
      *> data-division slot - only the options paragraph, the
      *> environment division and the procedure division - so the one
      *> place a data division, and so a REPORT SECTION, can stand
      *> inside an interface definition is a method prototype ("A
      *> method-definition in an interface-definition defines a method
      *> prototype", cite.py: OK §2023:10.6.1, the NOTE). That is the
      *> shape here: prototype SPEAK carries an (empty) REPORT SECTION
      *> and is otherwise a bare header.
      *> Expected: COBOL1519, the method-definition placement rule: a
      *>   method prototype is a method definition ("Method definitions
      *>   within an interface definition define method prototypes",
      *>   cite.py: OK §2023:9.3.7), and §2023:13.8.3 SR1 admits the report
      *>   section within a class definition "only in a factory definition
      *>   or an instance definition, but not in a method definition". The
      *>   prototype-body screen's §2023:10.6.2 SR4e restates it and draws
      *>   no second error (kb/Work PB6239). The refusal pins that message.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1M8NI.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM L1M8NI.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. L1M8NIF.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       DATA DIVISION.
       REPORT SECTION.
       PROCEDURE DIVISION.
       END METHOD SPEAK.
       END INTERFACE L1M8NIF.
*>--- test
*> id: l1m8-report-section-in-method
*> rules: [SR-13.8.3-1]
*> portable: unverified
*>---
      *> ISO §2023:13.8.3 SR1 — a REPORT SECTION in a METHOD definition
      *> Rule: "Within a class definition, the report section may be
      *>   specified only in a factory definition or an instance
      *>   definition, but not in a method definition."
      *>   cite.py: OK  §2023:13.8.3 SR1  (Syntax rule)
      *> Method RUNM of the instance definition declares an (empty)
      *> REPORT SECTION; nothing else in the program is wrong (the
      *> general format lets a REPORT SECTION hold no entries). The
      *> positive half is conformance:cases/13.8-Report-section/l1m8_report_section_placements.
      *> Expected: COBOL1519, the method-section arm; the .err pins
      *> its REPORT SECTION message (the FILE / SCREEN arms share the
      *> code).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1M8NM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1M8NMC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE L1M8NMC.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE L1M8NMC "NEW" RETURNING O.
           INVOKE O "RUNM".
           STOP RUN.
       END PROGRAM L1M8NM.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1M8NMC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. RUNM.
       DATA DIVISION.
       REPORT SECTION.
       PROCEDURE DIVISION.
       MAIN-M.
           CONTINUE.
       END METHOD RUNM.
       END OBJECT.
       END CLASS L1M8NMC.
*>--- test
*> id: l1m8_report_section_placements
*> rules: [SR-13.8.3-1]
*> accept: [2002, 2023]
*> portable: unverified
*>---
      *> ISO §2023:13.8.3 SR1 — a REPORT SECTION is legal in a program, a
      *> function, a factory and an instance definition (positive half)
      *> SR1: "The report section may be specified in a function
      *>   definition or a program definition. Within a class
      *>   definition, the report section may be specified only in a
      *>   factory definition or an instance definition, but not in a
      *>   method definition. The report section shall not be specified
      *>   within an interface definition."
      *>   cite.py: OK  §2023:13.8.3 SR1  (Syntax rule)
      *> The two prohibitions are the negatives
      *>   conformance:cases/13.8-Report-section/l1m8-report-section-in-method and
      *>   conformance:cases/13.8-Report-section/l1m8-report-section-in-interface.
      *> Each of the four legal owners declares its own FD + RD. The
      *>   program and the function run INITIATE / GENERATE / TERMINATE
      *>   on theirs, reporting LINE-COUNTER right after the GENERATE
      *>   (the factory and object legs: see below). Each detail is the
      *>   chronologically
      *>   first body group of its report, so no page fit test applies
      *>   (§2023:13.18.35.4 GR4), and its first LINE clause is absolute, so
      *>   "the report group's first line number is given by integer-1"
      *>   (OK §2023:13.18.35.4 GR5a) and LINE-COUNTER is set equal to it
      *>   (§2023:13.18.35.4 GR6); with one line and no NEXT GROUP that is the
      *>   final value (OK §2023:8.4.3.15.4 GR4). Distinct integers identify
      *>   the owner: program 2, function 3, factory 4, instance 5.
      *> The class inherits from BASE, so INVOKE ... "NEW" is available
      *>   for the instance leg.
      *> The FACTORY and OBJECT legs pin ACCEPTANCE only. A method is a
      *>   separate source element (§2023:3.164 "source unit excluding any
      *>   contained source units"), and a report cannot be driven from
      *>   it: §2023:8.4.6.2.2 makes a constant-, data-, record-, file- or
      *>   type-name declared in an object definition global, but NOT a
      *>   report-name, so INITIATE/TERMINATE R-F (and so any GENERATE)
      *>   is out of reach; §2023:8.4.6.2.5 makes PAGE-COUNTER/LINE-COUNTER
      *>   local unless the RD says GLOBAL, and §2023:13.18.27.3 SR4 forbids
      *>   GLOBAL in a factory or instance definition; §2023:8.4.6.2.1 lets a
      *>   local name be referenced only in its own source element. So
      *>   RUNF/RUNO name none of R-F, R-O, DET-F, DET-O, LINE-COUNTER or
      *>   PAGE-COUNTER. They OPEN/CLOSE the report file (a file-name
      *>   declared in an object definition IS global) and return the
      *>   leg's identifying integer, 4 or 5.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. L1M8FN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FN ASSIGN TO "l1m8rp-fn.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT-FN REPORT IS R-FN.
       LINKAGE SECTION.
       01 RES PIC 99.
       REPORT SECTION.
       RD R-FN PAGE LIMIT IS 10 LINES HEADING 1 FIRST DETAIL 2
           LAST DETAIL 8 FOOTING 9.
       01 DET-FN TYPE DE LINE 3.
          02 COLUMN 1 PIC X(8) VALUE "FUNCTION".
       PROCEDURE DIVISION RETURNING RES.
       MAIN-FN.
           OPEN OUTPUT RPT-FN.
           INITIATE R-FN.
           GENERATE DET-FN.
           MOVE LINE-COUNTER TO RES.
           TERMINATE R-FN.
           CLOSE RPT-FN.
           GOBACK.
       END FUNCTION L1M8FN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1M8RP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1M8RK
           FUNCTION L1M8FN.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-P ASSIGN TO "l1m8rp-p.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT-P REPORT IS R-P.
       WORKING-STORAGE SECTION.
       01 W-LC PIC 99.
       01 O USAGE OBJECT REFERENCE L1M8RK.
       REPORT SECTION.
       RD R-P PAGE LIMIT IS 10 LINES HEADING 1 FIRST DETAIL 2
           LAST DETAIL 8 FOOTING 9.
       01 DET-P TYPE DE LINE 2.
          02 COLUMN 1 PIC X(7) VALUE "PROGRAM".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT-P.
           INITIATE R-P.
           GENERATE DET-P.
           MOVE LINE-COUNTER TO W-LC.
           TERMINATE R-P.
           CLOSE RPT-P.
           DISPLAY "PROGRAM LC=" W-LC.
           MOVE FUNCTION L1M8FN TO W-LC.
           DISPLAY "FUNCTION LC=" W-LC.
           INVOKE L1M8RK "RUNF" RETURNING W-LC.
           DISPLAY "FACTORY LC=" W-LC.
           INVOKE L1M8RK "NEW" RETURNING O.
           INVOKE O "RUNO" RETURNING W-LC.
           DISPLAY "OBJECT LC=" W-LC.
           GOBACK.
       END PROGRAM L1M8RP.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1M8RK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-F ASSIGN TO "l1m8rp-f.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT-F REPORT IS R-F.
       REPORT SECTION.
       RD R-F PAGE LIMIT IS 10 LINES HEADING 1 FIRST DETAIL 2
           LAST DETAIL 8 FOOTING 9.
       01 DET-F TYPE DE LINE 4.
          02 COLUMN 1 PIC X(7) VALUE "FACTORY".
       PROCEDURE DIVISION.
       METHOD-ID. RUNF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC 99.
       PROCEDURE DIVISION RETURNING RES.
       MAIN-F.
           OPEN OUTPUT RPT-F.
           CLOSE RPT-F.
           MOVE 4 TO RES.
       END METHOD RUNF.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-O ASSIGN TO "l1m8rp-o.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT-O REPORT IS R-O.
       REPORT SECTION.
       RD R-O PAGE LIMIT IS 10 LINES HEADING 1 FIRST DETAIL 2
           LAST DETAIL 8 FOOTING 9.
       01 DET-O TYPE DE LINE 5.
          02 COLUMN 1 PIC X(6) VALUE "OBJECT".
       PROCEDURE DIVISION.
       METHOD-ID. RUNO.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC 99.
       PROCEDURE DIVISION RETURNING RES.
       MAIN-O.
           OPEN OUTPUT RPT-O.
           CLOSE RPT-O.
           MOVE 5 TO RES.
       END METHOD RUNO.
       END OBJECT.
       END CLASS L1M8RK.
