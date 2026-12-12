      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2-call-cd-arguments
      *> rules: [2002-GR-14.1.3-2, 2002-GR-14.1.3-6, 2002-GR-14.1.3-9]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> Arguments and the returning item of a CALL are items of a
      *> record under a CD entry (§2002:A.1.1.2), which 2002 admits:
      *> §2002:14.8.4.2 SR3 "a data item defined in the file,
      *> working-storage, local-storage, linkage, or communication
      *> section" and SR7 for the RETURNING identifier-3.
      *> G2PDS01S is a separately compiled program, named by a literal,
      *> with no program-specifier and no NESTED phrase.
      *> §2002:14.1.3 GR2 - "The correspondence between the arguments
      *> and the formal parameters is established on a positional
      *> basis": the four arguments are distinct, so any other pairing
      *> shows in the callee's line.
      *> §2002:14.1.3 GR9 - by content "as if this record does not
      *> occupy the same storage area as the argument", "of the same
      *> length as the argument", and "That argument is moved to this
      *> allocated record without conversion": CN (PIC S9(4) SIGN
      *> LEADING SEPARATE, -7) lands in the PIC X(5) formal L-N as its
      *> five characters "-0007".  A MOVE would drop the separate sign
      *> (§2002:14.8.24.3 GR4a) and give "0007 ", so the line tells a
      *> raw copy from a conversion.  The callee's stores into L-X and
      *> L-N leave CX and CN unchanged.
      *> By reference (§2002:14.1.3 GR8) CK and CY are the formals, so
      *> the callee's ADD 1 and MOVE "QQQ" are seen by the caller.
      *> §2002:14.1.3 GR6 - data-name-2 L-R is "the name used in the
      *> function, method, or program for the result that is returned
      *> to the activating element"; §2002:14.5.5 "the result is placed
      *> in the data item referenced by that RETURNING phrase": CR gets
      *> L-K * 2 = 22 * 2 = 44.
      *> Signed items are SIGN LEADING SEPARATE (§2002:13.16.50.3 GR6b),
      *> so they display as "+0021".  Formals have the arguments'
      *> lengths (§2002:14.7.1.2.1, 14.7.1.2.2 rule 1).
      *>   CALLEE X=[ABCDEFGHIJ] K=+0021 N=[-0007] Y=[XYZ]
      *>   CALLER X=[ABCDEFGHIJ] K=+0022 N=-0007 Y=[QQQ] R=+0044
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PDS01.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT.
       01  CREC.
           05 CX PIC X(10).
           05 CN PIC S9(4) SIGN IS LEADING SEPARATE.
           05 CK PIC S9(4) SIGN IS LEADING SEPARATE.
           05 CY PIC X(3).
           05 CR PIC S9(4) SIGN IS LEADING SEPARATE.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCDEFGHIJ" TO CX
           MOVE -7 TO CN
           MOVE 21 TO CK
           MOVE "XYZ" TO CY
           MOVE 0 TO CR
           CALL "G2PDS01S" USING BY CONTENT CX BY REFERENCE CK
                BY CONTENT CN BY REFERENCE CY
                RETURNING CR
           DISPLAY "CALLER X=[" CX "] K=" CK " N=" CN
                   " Y=[" CY "] R=" CR
           GOBACK.
       END PROGRAM G2PDS01.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PDS01S.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-X PIC X(10).
       01  L-K PIC S9(4) SIGN IS LEADING SEPARATE.
       01  L-N PIC X(5).
       01  L-Y PIC X(3).
       01  L-R PIC S9(4) SIGN IS LEADING SEPARATE.
       PROCEDURE DIVISION USING L-X L-K L-N L-Y RETURNING L-R.
       SUB-P.
           DISPLAY "CALLEE X=[" L-X "] K=" L-K " N=[" L-N
                   "] Y=[" L-Y "]"
           MOVE "ZZZZZZZZZZ" TO L-X
           MOVE "99999" TO L-N
           ADD 1 TO L-K
           MOVE "QQQ" TO L-Y
           COMPUTE L-R = L-K * 2
           GOBACK.
       END PROGRAM G2PDS01S.
      *>--- test
      *> id: g2-pd-byref-same-storage
      *> rules: [2002-GR-14.1.3-8]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.1.3 GR8 - "If the argument is passed by reference,
      *>   the activated runtime element operates as if the formal
      *>   parameter occupies the same storage area as the argument."
      *> Three arguments, each passed BY REFERENCE TWICE so that two
      *>   formals (§2002:14.1.3 GR2: "established on a positional
      *>   basis") stand for one argument: a store through the first is
      *>   seen through the second inside the callee, and by the caller.
      *>   A copy (by-content semantics) shows neither.
      *>   1 CALL, working-storage WS-A.
      *>   2 CALL, a COMMUNICATION SECTION CD record item: 2002 admits it
      *>     (§2002:14.8.4.2 SR3: "a data item defined in the file,
      *>     working-storage, local-storage, linkage, or communication
      *>     section"). CDIN-REC implicitly redefines the CD's record
      *>     area (§2002:A.1.2.2 SR5), and SYMBOLIC QUEUE IN-QUEUE is
      *>     "an elementary alphanumeric data item of 12 characters
      *>     occupying positions 1 through 12 in the record"
      *>     (§2002:A.1.2.3 GR2a), so CD-Q is IN-QUEUE's storage. The
      *>     facility is obsolete (COBOL0903 warning does not fail it).
      *>   3 INVOKE, working-storage WS-B, into a method's formals.
      *> DERIVATION.
      *>   L-B AFTER L-A MOVE [ZZZZZZ] - L-A and L-B are both WS-A.
      *>   SUB SEES L-C [ORDERS      ] - the caller's MOVE "ORDERS" TO
      *>     IN-QUEUE is in CD-Q's storage, which L-C occupies.
      *>   L-D AFTER L-C MOVE [CHANGEDQUEUE] - L-C and L-D are CD-Q.
      *>   M-B AFTER M-A MOVE [MMMMMM] - M-A and M-B are both WS-B.
      *>   WS-A [ZZZZZZ] / CD-Q [CHANGEDQUEUE] / QUEUE[CHANGEDQUEUE] /
      *>   WS-B [MMMMMM] - the callee's stores are in the caller's
      *>     items, and IN-QUEUE shares CD-Q's positions 1-12.
      *> Fails if: any argument is copied in or out (a bracket shows the
      *>   old value), or the CD record is not the CD area (QUEUE line).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PDBR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2PDBRC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O    USAGE OBJECT REFERENCE G2PDBRC.
       01  WS-A PIC X(6) VALUE "WSWSWS".
       01  WS-B PIC X(6) VALUE "BBBBBB".
       COMMUNICATION SECTION.
       CD  CDIN FOR INPUT
           SYMBOLIC QUEUE IS IN-QUEUE
           SYMBOLIC SOURCE IS IN-SOURCE
           TEXT LENGTH IS IN-LEN
           END KEY IS IN-END
           STATUS KEY IS IN-STATUS
           MESSAGE COUNT IS IN-COUNT.
       01  CDIN-REC.
           05  CD-Q   PIC X(12).
           05  FILLER PIC X(75).
       PROCEDURE DIVISION.
       P1.
           MOVE "ORDERS" TO IN-QUEUE.
           CALL "G2PDBRS" USING BY REFERENCE WS-A WS-A CD-Q CD-Q.
           INVOKE G2PDBRC "NEW" RETURNING O.
           INVOKE O "M1" USING BY REFERENCE WS-B WS-B.
           DISPLAY "WS-A [" WS-A "]".
           DISPLAY "CD-Q [" CD-Q "]".
           DISPLAY "QUEUE[" IN-QUEUE "]".
           DISPLAY "WS-B [" WS-B "]".
           GOBACK.
       END PROGRAM G2PDBR.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PDBRS.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-A PIC X(6).
       01  L-B PIC X(6).
       01  L-C PIC X(12).
       01  L-D PIC X(12).
       PROCEDURE DIVISION USING L-A L-B L-C L-D.
       P2.
           MOVE "ZZZZZZ" TO L-A.
           DISPLAY "L-B AFTER L-A MOVE [" L-B "]".
           DISPLAY "SUB SEES L-C [" L-C "]".
           MOVE "CHANGEDQUEUE" TO L-C.
           DISPLAY "L-D AFTER L-C MOVE [" L-D "]".
           GOBACK.
       END PROGRAM G2PDBRS.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2PDBRC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01  M-A PIC X(6).
       01  M-B PIC X(6).
       PROCEDURE DIVISION USING M-A M-B.
       P3.
           MOVE "MMMMMM" TO M-A.
           DISPLAY "M-B AFTER M-A MOVE [" M-B "]".
       END METHOD M1.
       END OBJECT.
       END CLASS G2PDBRC.
      *>--- test
      *> id: g2-pd-format3-in-method
      *> rules: [2002-SR-14.1.2-12]
      *> portable: unverified
      *>---
      *> §2002:14.1.2 SR12 - "Format 3 may be specified in a source
      *>   element if and only if that source element is a factory
      *>   definition, an instance definition, or an interface
      *>   definition, but not in a method definition." Factory method
      *>   OUTER writes a Format 3 division holding method INNER: the
      *>   "but not in a method definition" arm, refused although OUTER
      *>   sits inside a factory definition. Formats 1 and 2
      *>   (§2002:14.1.1) hold no method-definition, so no other reading
      *>   is legal.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2PDF3R INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. OUTER.
       PROCEDURE DIVISION.
       METHOD-ID. INNER.
       PROCEDURE DIVISION.
           DISPLAY "INNER".
       END METHOD INNER.
       END METHOD OUTER.
       END FACTORY.
       END CLASS G2PDF3R.
      *>--- test
      *> id: g2-pd-format3-in-program
      *> rules: [2002-SR-14.1.2-12]
      *> portable: unverified
      *>---
      *> §2002:14.1.2 SR12 - "Format 3 may be specified in a source
      *>   element if and only if that source element is a factory
      *>   definition, an instance definition, or an interface
      *>   definition, but not in a method definition." A program
      *>   definition is not one of the three: program G2PDF3P's
      *>   Format 3 division holding method SHOWIT is refused (the "only
      *>   if" arm). Formats 1 and 2 (§2002:14.1.1) hold no
      *>   method-definition, so no other reading is legal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PDF3P.
       PROCEDURE DIVISION.
       METHOD-ID. SHOWIT.
       PROCEDURE DIVISION.
           DISPLAY "M".
       END METHOD SHOWIT.
       END PROGRAM G2PDF3P.
      *>--- test
      *> id: g2-pd-format3-oo-elements
      *> rules: [2002-SR-14.1.2-12]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.1.2 SR12 - "Format 3 may be specified in a source
      *>   element if and only if that source element is a factory
      *>   definition, an instance definition, or an interface
      *>   definition, but not in a method definition." The GRANTED
      *>   arms, all three: Format 3 (§2002:14.1.1: PROCEDURE DIVISION.
      *>   [ { method-definition } ... ]) in the factory definition of
      *>   G2PDF3C, in its instance (OBJECT) definition, and in the
      *>   interface definition G2PDF3I. (§2002:14.1.2 SR13 makes the
      *>   object-oriented format the only one those three may take.)
      *> DERIVATION - each line is printed by a method defined inside
      *>   one of the Format 3 procedure divisions, so each line shows
      *>   that division accepted and its method definition bound:
      *>   FACTORY-METHOD - INVOKE G2PDF3C "FM" (factory Format 3).
      *>   INSTANCE-METHOD - INVOKE O "IM" (instance Format 3).
      *>   VIA-INTERFACE - INVOKE S "SPEAK" through a reference typed
      *>     by G2PDF3I, whose Format 3 division holds the SPEAK
      *>     method prototype the OBJECT paragraph IMPLEMENTS.
      *> Fails if: any of the three Format 3 divisions is refused, or a
      *>   method inside one is not bound (a line missing).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PDF3M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2PDF3C
           INTERFACE G2PDF3I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE G2PDF3C.
       01 S USAGE OBJECT REFERENCE G2PDF3I.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE G2PDF3C "FM"
           INVOKE G2PDF3C "NEW" RETURNING O
           INVOKE O "IM"
           SET S TO O
           INVOKE S "SPEAK"
           GOBACK.
       END PROGRAM G2PDF3M.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. G2PDF3I.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
       END METHOD SPEAK.
       END INTERFACE G2PDF3I.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2PDF3C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE G2PDF3I.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. FM.
       PROCEDURE DIVISION.
       FM-P.
           DISPLAY "FACTORY-METHOD".
       END METHOD FM.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS G2PDF3I.
       PROCEDURE DIVISION.
       METHOD-ID. IM.
       PROCEDURE DIVISION.
       IM-P.
           DISPLAY "INSTANCE-METHOD".
       END METHOD IM.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
       SP-P.
           DISPLAY "VIA-INTERFACE".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS G2PDF3C.
      *>--- test
      *> id: g2-pd-raising-ec-user
      *> rules: [2002-SR-14.1.2-7]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> §2002:14.1.2 SR7 - "Exception-name-1 shall be a level-3
      *>   exception-name for EC-USER." The ACCEPTED arm: a procedure
      *>   division header RAISING EC-USER-BAD.
      *> §2002:14.5.12.1 - "The level-3 exceptions-names for
      *>   user-defined exceptions shall start with the characters"
      *>   'EC-USER-' and end with a suffix of basic letters, digits,
      *>   hyphen and underscore: EC-USER-BAD is one. "All user-defined
      *>   exception conditions shall be non-fatal"; "Checking is not
      *>   enabled unless the TURN directive is used to enable checking
      *>   for the exception" (the >>TURN below enables it).
      *> The header is load-bearing: §2002:14.8.13.2 SR3 requires an
      *>   EC-USER name in a RAISING phrase of EXIT (and so of GOBACK)
      *>   to be "specified in the RAISING phrase of the procedure
      *>   division header of the source element in which this EXIT
      *>   statement is contained".
      *> DERIVATION.
      *>   IN SUB - G2PDR1S runs (CALL).
      *>   CAUGHT [EC-USER-BAD     ] - §2002:14.8.17.3 GR1: a GOBACK in
      *>     a called program "operates as if executing an EXIT PROGRAM
      *>     statement with the RAISING phrase"; §2002:14.8.13.3 GR3/GR3a:
      *>     "an exception condition is raised in the activating runtime
      *>     element if checking for that exception condition is enabled
      *>     in the activating runtime element", and it is
      *>     exception-name-1. Non-fatal with an applicable USE
      *>     (§2002:14.5.12.1.3 GR2): "the associated declarative is
      *>     executed". EXCEPTION-STATUS (§2002:15.28.2 RV1) is the
      *>     31-character left-justified name, moved to X(16).
      *>   AFTER - §2002:14.5.12.1.3: "If execution of the declarative
      *>     completes normally, execution continues as specified in the
      *>     statement for normal execution": after the CALL.
      *> Fails if: the header is refused (SR7 over-applied to a level-3
      *>   EC-USER name), the header is ignored so the raise is lost
      *>   (no CAUGHT line), or the raise is not EC-USER-BAD.
       >>TURN EC-USER-BAD CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PDR1M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-EC PIC X(16).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-BAD.
       D1-P.
           MOVE FUNCTION EXCEPTION-STATUS TO WS-EC
           DISPLAY "CAUGHT [" WS-EC "]".
       END DECLARATIVES.
       M SECTION.
       M-P.
           CALL "G2PDR1S"
           DISPLAY "AFTER"
           STOP RUN.
       END PROGRAM G2PDR1M.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PDR1S.
       PROCEDURE DIVISION RAISING EC-USER-BAD.
       S-P.
           DISPLAY "IN SUB".
           GOBACK RAISING EXCEPTION EC-USER-BAD.
       END PROGRAM G2PDR1S.
      *>--- test
      *> id: g2-pd-raising-ec-user-level2
      *> rules: [2002-SR-14.1.2-7]
      *> portable: unverified
      *>---
      *> §2002:14.1.2 SR7 - "Exception-name-1 shall be a level-3
      *>   exception-name for EC-USER." EC-USER itself is a level-2
      *>   name (§2002:14.5.12.1: "Level-2 consists of the
      *>   exception-names EC-ARGUMENT", ..., EC-USER, ...); a level-3
      *>   user name shall start with 'EC-USER-' and carry a suffix.
      *>   The header violates SR7 and is refused at the RAISING
      *>   operand.
      *> Fails if: the level-2 EC-USER is taken as a user exception.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PDR3.
       PROCEDURE DIVISION RAISING EC-USER.
       P1.
           GOBACK.
       END PROGRAM G2PDR3.
      *>--- test
      *> id: g2-pd-raising-other-class
      *> rules: [2002-SR-14.1.2-7]
      *> portable: unverified
      *>---
      *> §2002:14.1.2 SR7 - "Exception-name-1 shall be a level-3
      *>   exception-name for EC-USER." EC-SIZE-OVERFLOW is a level-3
      *>   exception-name (§2002:14.5.12.1: "The lowest level, level-3,
      *>   consists of the level-2 names suffixed by a hyphen and
      *>   additional characters"; §2002:14.5.12.1.5 lists
      *>   "EC-SIZE-OVERFLOW Fatal Arithmetic overflow in calculation")
      *>   but it is under EC-SIZE, not EC-USER, so the header violates
      *>   SR7 and the source element shall be refused at the RAISING
      *>   operand.
      *> Fails if: any level-3 name is accepted in the header.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PDR2.
       PROCEDURE DIVISION RAISING EC-SIZE-OVERFLOW.
       P1.
           GOBACK.
       END PROGRAM G2PDR2.
