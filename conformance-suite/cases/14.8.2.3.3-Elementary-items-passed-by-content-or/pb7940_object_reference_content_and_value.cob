      *>--- conformance-case
      *> id: pb7940_object_reference_content_and_value
      *> rules: [SR-14.8.2.3.3-p2, 2014-SR-14.8.1.2.2-p2,
      *>    2002-SR-14.7.1.2.2-p2, GR-14.2.3-9, GR-14.2.3-10,
      *>    2014-GR-14.2.3-9, 2014-GR-14.2.3-10, 2002-GR-14.1.3-9,
      *>    2002-GR-14.1.3-10, 2002-SR-8.4.2.2.2-8,
      *>    2014-SR-8.4.2.2.2-10, SR-8.4.3.2.3-10, 2002-SR-14.8.4.2-19,
      *>    2014-SR-14.9.4.2-22, SR-14.9.4.3-22]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Fails if a sender that SET would accept is refused, or the
      *> callee does not receive its reference.
      *> kb/Work PB7940. An object reference passed BY CONTENT or BY
      *> VALUE conforms to its formal parameter when a SET statement
      *> with the argument as the sending operand and the formal
      *> parameter as the receiving operand is valid (2023 14.8.2.3.3,
      *> the paragraph on pointers and object references; 2014
      *> 14.8.1.2.2; 2002 14.7.1.2.2), and the allocated record is
      *> filled by that SET (GR9 and GR10 of the procedure division
      *> header: 2023 and 2014 14.2.3, 2002 14.1.3). A SET takes a
      *> subclass reference for a superclass one, a class that
      *> implements an interface for the interface, and any object
      *> reference for a universal one, and a data pointer for a data
      *> pointer (the two last pairs before BYNAME).
      *> Each line below is one such pair. A compiler that wants the
      *> argument and the formal of one description ends the run at
      *> the first of them; one that loses the object's own class
      *> prints BASE for DERI. The first three lines pass a null
      *> reference, which is NULL in the activated element too. The
      *> last two lines fail if a SET of the formal reaches the
      *> argument, which a record of its own forbids (the activated
      *> programs set their formals to NULL).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB7940I.
       PROCEDURE DIVISION.
       METHOD-ID. NAME-IT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
       END METHOD NAME-IT.
       END INTERFACE PB7940I.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7940B INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE INTERFACE PB7940I.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS PB7940I.
       PROCEDURE DIVISION.
       METHOD-ID. NAME-IT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
       P.
           MOVE "BASE" TO R.
       END METHOD NAME-IT.
       END OBJECT.
       END CLASS PB7940B.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7940F.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7940B.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L USAGE OBJECT REFERENCE PB7940B.
       01 R PIC X(4).
       PROCEDURE DIVISION USING BY VALUE L RETURNING R.
       P.
           IF L = NULL MOVE "NULL" TO R
           ELSE INVOKE L "NAME-IT" RETURNING R END-IF
           GOBACK.
       END FUNCTION PB7940F.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7940D INHERITS FROM PB7940B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7940B FUNCTION PB7940F.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. NAME-IT OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
       P.
           MOVE "DERI" TO R.
       END METHOD NAME-IT.
       METHOD-ID. SEND-SELF.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 W-N PIC X(4).
       PROCEDURE DIVISION.
       P.
           MOVE FUNCTION PB7940F(SELF) TO W-N
           DISPLAY "SELF " W-N.
       END METHOD SEND-SELF.
       END OBJECT.
       END CLASS PB7940D.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7940A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7940B CLASS PB7940D
           INTERFACE PB7940I FUNCTION PB7940F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D USAGE OBJECT REFERENCE PB7940D.
       01 B USAGE OBJECT REFERENCE PB7940B.
       01 I USAGE OBJECT REFERENCE PB7940I.
       01 U USAGE OBJECT REFERENCE.
       01 X PIC X VALUE "X".
       01 X-N PIC X(4).
       01 PT USAGE POINTER.
       01 TT TYPEDEF STRONG.
          05 TD USAGE OBJECT REFERENCE PB7940D OCCURS 2.
       01 T TYPE TT.
       PROCEDURE DIVISION.
       M-P.
           MOVE FUNCTION PB7940F(D) TO X-N DISPLAY X-N
           CALL "PB7940S1" AS NESTED USING BY CONTENT D
           CALL "PB7940S2" AS NESTED USING BY VALUE D
           INVOKE PB7940D "NEW" RETURNING D
           INVOKE PB7940B "NEW" RETURNING B
           INVOKE PB7940D "NEW" RETURNING TD(2)
           SET I TO D SET U TO D
           MOVE FUNCTION PB7940F(D) TO X-N DISPLAY X-N
           MOVE FUNCTION PB7940F(B) TO X-N DISPLAY X-N
           MOVE FUNCTION PB7940F(TD(2)) TO X-N DISPLAY X-N
           CALL "PB7940S1" AS NESTED USING BY CONTENT D
           CALL "PB7940S1" AS NESTED USING BY CONTENT TD(2)
           CALL "PB7940S2" AS NESTED USING BY VALUE D
           CALL "PB7940S3" AS NESTED USING BY CONTENT D
           CALL "PB7940S3" AS NESTED USING BY CONTENT I
           CALL "PB7940S3" AS NESTED USING BY CONTENT U
           CALL "PB7940S4" AS NESTED USING BY VALUE D
           CALL "PB7940S4" AS NESTED USING BY VALUE I
           CALL "PB7940S5" AS NESTED USING BY CONTENT D
           CALL "PB7940S6" AS NESTED USING BY VALUE B
           SET PT TO ADDRESS OF X
           CALL "PB7940S7" AS NESTED USING BY CONTENT PT
           CALL "PB7940S8" AS NESTED USING BY VALUE PT
           CALL "PB7940N" USING BY CONTENT D
           INVOKE D "SEND-SELF"
           IF PT = NULL DISPLAY "LOST" ELSE DISPLAY "KEPT" END-IF
           IF D = NULL DISPLAY "LOST" ELSE DISPLAY "KEPT" END-IF
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7940S1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       LINKAGE SECTION.
       01 L USAGE OBJECT REFERENCE PB7940B.
       PROCEDURE DIVISION USING L.
       S-P.
           IF L = NULL DISPLAY "S1 NULL"
           ELSE INVOKE L "NAME-IT" RETURNING W DISPLAY "S1 " W END-IF
           SET L TO NULL
           GOBACK.
       END PROGRAM PB7940S1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7940S2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       LINKAGE SECTION.
       01 L USAGE OBJECT REFERENCE PB7940B.
       PROCEDURE DIVISION USING BY VALUE L.
       S-P.
           IF L = NULL DISPLAY "S2 NULL"
           ELSE INVOKE L "NAME-IT" RETURNING W DISPLAY "S2 " W END-IF
           SET L TO NULL
           GOBACK.
       END PROGRAM PB7940S2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7940S3.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION USING L.
       S-P.
           IF L = NULL DISPLAY "S3 NULL" ELSE DISPLAY "S3 OBJECT" END-IF
           SET L TO NULL
           GOBACK.
       END PROGRAM PB7940S3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7940S4.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION USING BY VALUE L.
       S-P.
           IF L = NULL DISPLAY "S4 NULL" ELSE DISPLAY "S4 OBJECT" END-IF
           GOBACK.
       END PROGRAM PB7940S4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7940S5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       LINKAGE SECTION.
       01 L USAGE OBJECT REFERENCE PB7940I.
       PROCEDURE DIVISION USING L.
       S-P.
           INVOKE L "NAME-IT" RETURNING W DISPLAY "S5 " W
           GOBACK.
       END PROGRAM PB7940S5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7940S6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       LINKAGE SECTION.
       01 L USAGE OBJECT REFERENCE PB7940I.
       PROCEDURE DIVISION USING BY VALUE L.
       S-P.
           INVOKE L "NAME-IT" RETURNING W DISPLAY "S6 " W
           GOBACK.
       END PROGRAM PB7940S6.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7940S7.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L USAGE POINTER.
       01 LX PIC X BASED.
       PROCEDURE DIVISION USING L.
       S-P.
           SET ADDRESS OF LX TO L
           DISPLAY "S7 " LX
           SET L TO NULL
           GOBACK.
       END PROGRAM PB7940S7.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7940S8.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L USAGE POINTER.
       01 LX PIC X BASED.
       PROCEDURE DIVISION USING BY VALUE L.
       S-P.
           SET ADDRESS OF LX TO L
           DISPLAY "S8 " LX
           SET L TO NULL
           GOBACK.
       END PROGRAM PB7940S8.
       END PROGRAM PB7940A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7940N.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7940B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       LINKAGE SECTION.
       01 L USAGE OBJECT REFERENCE PB7940B.
       PROCEDURE DIVISION USING L.
       P.
           INVOKE L "NAME-IT" RETURNING W
           DISPLAY "BYNAME " W
           SET L TO NULL
           GOBACK.
       END PROGRAM PB7940N.
