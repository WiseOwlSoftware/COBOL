      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: w73d2_pb1119_propagate_on
      *> rules: [GR-7.3.21.4-1, GR-7.3.21.4-2, GR-7.3.21.4-3, GR-14.6.13.1.3-6]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> kb/Work PB1119 - >>PROPAGATE ON makes an unhandled FATAL
      *> exception condition propagate to the activating element.
      *> ISO 7.3.21.4 GR1: "automatic propagation of exception
      *> conditions becomes enabled for functions, methods, and
      *> programs that follow in the compilation group".
      *>   cite.py --check 7.3.21.4 -> OK  7.3.21.4 1)
      *> ISO 14.6.13.1.3 6): checking enabled, not EC-FLOW-GLOBAL-*,
      *> "and there is an applicable PROPAGATE ON directive, the
      *> exception condition is propagated as if a GOBACK statement
      *> with the RAISING LAST EXCEPTION phrase were executed".
      *>   cite.py --check 14.6.13.1.3 -> OK  14.6.13.1.3 6)
      *> ISO 14.9.18.4 GR1 b) 3.: the condition "is set to exist in
      *> the activating runtime element" (raised there when checking
      *> is enabled there) - so W73D2PA's USE declarative runs and
      *> RESUMEs, and the statement after each CALL runs.
      *> Expected, derived from the rules above:
      *>  W73D2PB: STRING overflows (EC-OVERFLOW-STRING is NONFATAL;
      *>   14.6.13.1.4 4) - execution continues; not propagated),
      *>   then E(I) with I = 7 on OCCURS 3 raises the FATAL
      *>   EC-BOUND-SUBSCRIPT with no handler in PB -> propagated;
      *>   "B AFTER SUBSCRIPT" is never displayed.
      *>  W73D2PC calls W73D2PD, whose DIVIDE by zero raises the
      *>   FATAL EC-SIZE-ZERO-DIVIDE with no SIZE ERROR phrase and no
      *>   handler -> propagated to PC, raised there (checking on),
      *>   no handler in PC and PC is under PROPAGATE ON -> propagated
      *>   again to PA, whose declarative catches it.
      *>  W73D2PE follows >>PROPAGATE OFF (7.3.21.4 GR3) and handles
      *>   its own condition with its own declarative + RESUME.
       >>TURN EC-BOUND-SUBSCRIPT EC-SIZE-ZERO-DIVIDE CHECKING ON
       >>TURN EC-OVERFLOW-STRING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W73D2PA.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-ALL.
           DISPLAY "A CAUGHT " FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
           CALL "W73D2PB".
           DISPLAY "A AFTER B".
           CALL "W73D2PC".
           DISPLAY "A AFTER C".
           CALL "W73D2PE".
           DISPLAY "A AFTER E".
           STOP RUN.
       END PROGRAM W73D2PA.
       >>PROPAGATE ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W73D2PB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 3.
       01 I PIC 99 VALUE 7.
       01 S PIC X(3).
       PROCEDURE DIVISION.
           STRING "ABCDEF" DELIMITED BY SIZE INTO S.
           DISPLAY "B CONTINUES S=" S.
           MOVE "1" TO E(I).
           DISPLAY "B AFTER SUBSCRIPT".
           GOBACK.
       END PROGRAM W73D2PB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W73D2PC.
       PROCEDURE DIVISION.
           CALL "W73D2PD".
           DISPLAY "C AFTER D".
           GOBACK.
       END PROGRAM W73D2PC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W73D2PD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Z PIC 9 VALUE 0.
       01 X PIC 9(4) VALUE 10.
       PROCEDURE DIVISION.
           DIVIDE Z INTO X.
           DISPLAY "D AFTER DIVIDE".
           GOBACK.
       END PROGRAM W73D2PD.
       >>PROPAGATE OFF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W73D2PE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 3.
       01 I PIC 99 VALUE 9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DX SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
           DISPLAY "E CAUGHT " FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
           MOVE "1" TO E(I).
           DISPLAY "E AFTER SUBSCRIPT".
           GOBACK.
       END PROGRAM W73D2PE.
      *>--- test
      *> id: l1c21_propagate_default_off
      *> rules: [GR-7.3.21.4-4]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> ISO §2023:7.3.21.4 GR4 — no PROPAGATE directive: nothing propagates
      *> "The default for a compilation group is PROPAGATE OFF."
      *>   cite.py --check 7.3.21.4 -> OK  §2023:7.3.21.4 GR4  (General rules)
      *> What ON would do instead (the behaviour the default excludes),
      *> §2023:7.3.21.4 GR2: "any exception condition raised and not handled
      *> by either an exception phrase or exception processing
      *> procedures in that runtime element shall be propagated as
      *> though a GOBACK RAISING LAST statement were executed in a
      *> declarative for that exception condition."
      *>   cite.py --check 7.3.21.4 -> OK  §2023:7.3.21.4 GR2  (General rules)
      *> This compilation group has NO >>PROPAGATE directive, so both
      *> programs run with automatic propagation DISABLED.
      *> L1C21I raises EC-OVERFLOW-STRING (checking enabled by the TURN
      *> directive above): STRING "ABCDEF" DELIMITED BY SIZE INTO a
      *> PIC X(3) item, no ON OVERFLOW phrase, no declaratives.
      *>   §2023:14.9.43.4 GR3c: the sending value is transferred "until all
      *>   data has been transferred or the end of the data item
      *>   referenced by identifier-3 has been reached" -> T = "ABC".
      *>   cite.py --check 14.9.43.4 -> OK  §2023:14.9.43.4 GR3c  (General
      *>   rules)
      *>   §2023:14.9.43.4 GR8d: "If the ON OVERFLOW phrase is not specified,
      *>   execution continues as specified in 14.6.13.1.4, Nonfatal
      *>   exception conditions."
      *>   cite.py --check 14.9.43.4 -> OK  §2023:14.9.43.4 GR8d  (General
      *>   rules)
      *>   §2023:14.6.13.1.4 (checking enabled): no conditional phrase (1),
      *>   no PERFORM WHEN (2), no applicable USE in L1C21I (3), so
      *>   item 4: "Execution of the statement continues as specified in
      *>   the rules for that statement."
      *>   cite.py --check 14.6.13.1.4 -> OK  §2023:14.6.13.1.4 GR4
      *>   (Nonfatal exception conditions)
      *> L1C21H has a USE AFTER EXCEPTION CONDITION EC-OVERFLOW-STRING
      *> declarative that would run if the exception were propagated to
      *> its CALL statement (the PROPAGATE ON behaviour).
      *> Expected output, derived:
      *>   "H CALLS I"                     — before the CALL.
      *>   "I CONTINUED ABC"               — OFF: L1C21I is not left by
      *>                                     an implied GOBACK RAISING
      *>                                     LAST; it continues (item 4)
      *>                                     with T = "ABC" (GR3c).
      *>   "I STATUS EC-OVERFLOW-STRING"   — the exception WAS raised
      *>                                     and unhandled: §2023:15.33.3 the
      *>                                     last exception status name
      *>                                     (cite.py --check 15.33.3 ->
      *>                                     OK  §2023:15.33.3 RV1).
      *>   "H AFTER CALL"                  — L1C21H's declarative is NOT
      *>                                     entered: nothing was
      *>                                     propagated to its CALL.
      *>   (Under PROPAGATE ON the two "I" lines would be missing and an
      *>   "H DECLARATIVE" line would precede "H AFTER CALL".)
       >>TURN EC-OVERFLOW-STRING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C21H.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H-SEC SECTION.
           USE AFTER EXCEPTION CONDITION EC-OVERFLOW-STRING.
       H-PARA.
           DISPLAY "H DECLARATIVE".
       END DECLARATIVES.
       M-SEC SECTION.
       M-PARA.
           DISPLAY "H CALLS I"
           CALL "L1C21I"
           DISPLAY "H AFTER CALL"
           STOP RUN.
       END PROGRAM L1C21H.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C21I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC X(3) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STRING "ABCDEF" DELIMITED BY SIZE INTO T
           DISPLAY "I CONTINUED " T
           DISPLAY "I STATUS " FUNCTION EXCEPTION-STATUS
           GOBACK.
       END PROGRAM L1C21I.
