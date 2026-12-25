      *>--- conformance-case
      *> id: strong14-byref-legal
      *> rules: [SR-14.8.2.3.2-p1, SR-14.8.2.3.2-p3,
      *>    2014-SR-14.8.1.2.1-p1, 2002-SR-14.7.1.2.1-p1,
      *>    GR-14.8.2.3.2-1, 2014-SR-14.8.1.2.1-1,
      *>    2002-SR-14.7.1.2.1-1, GR-14.8.2.3.2-2,
      *>    2014-SR-14.8.1.2.1-2, 2002-SR-14.7.1.2.1-2,
      *>    GR-14.8.2.3.2-3, 2014-SR-14.8.1.2.1-3,
      *>    2002-SR-14.7.1.2.1-3, SR-14.8.2.3.2-p2,
      *>    2014-SR-14.8.1.2.1-p2, 2002-SR-14.7.1.2.1-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.8.2.3.2: "If either the formal parameter or the
      *> corresponding argument is an object reference, the
      *> corresponding argument or formal parameter shall be an object
      *> reference following these rules:" 1) "If either the argument
      *> or the formal parameter is a universal object reference, the
      *> corresponding formal parameter or argument shall be a
      *> universal object reference." 2) "If either the argument or the
      *> formal parameter is described with an interface-name, the
      *> corresponding formal parameter or argument shall be described
      *> with the same interface-name." 3) "If either the argument or
      *> the formal parameter is described with a class-name, the
      *> corresponding formal parameter or argument shall be described
      *> with the same class-name, and the FACTORY and ONLY phrases
      *> shall be the same." And: "If either the argument or the formal
      *> parameter is of class pointer, the corresponding formal
      *> parameter or argument shall be of class pointer and the
      *> corresponding items shall be of the same category. If either
      *> is a restricted pointer, both shall be restricted and of the
      *> same type." (The 2002 text, 14.7.1.2.1, and the 2014 text,
      *> 14.8.1.2.1, state the same.) Each CALL passes an argument
      *> described as its formal parameter is: a universal object
      *> reference, an alphanumeric item, an interface reference, a
      *> class reference, a data-pointer and a restricted data-pointer.
      *> The control of the flagged tests. Fails if any CALL is
      *> refused.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. S14BIA.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE S14BIA.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. S14BIB.
       PROCEDURE DIVISION.
       METHOD-ID. PONG.
       PROCEDURE DIVISION.
       END METHOD PONG.
       END INTERFACE S14BIB.
       IDENTIFICATION DIVISION.
       CLASS-ID. S14BCA.
       END CLASS S14BCA.
       IDENTIFICATION DIVISION.
       CLASS-ID. S14BCB.
       END CLASS S14BCB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14BRM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S14BCA
           CLASS S14BCB
           INTERFACE S14BIA
           INTERFACE S14BIB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1 TYPEDEF STRONG.
           05 F1 PIC X.
       01 T2 TYPEDEF STRONG.
           05 F2 PIC 9.
       01 WU USAGE OBJECT REFERENCE.
       01 WX PIC X(8) VALUE "ABCDEFGH".
       01 WIA USAGE OBJECT REFERENCE S14BIA.
       01 WIB USAGE OBJECT REFERENCE S14BIB.
       01 WCA USAGE OBJECT REFERENCE S14BCA.
       01 WCB USAGE OBJECT REFERENCE S14BCB.
       01 WCF USAGE OBJECT REFERENCE FACTORY OF S14BCA.
       01 WCO USAGE OBJECT REFERENCE S14BCA ONLY.
       01 WDP USAGE POINTER.
       01 WPP USAGE PROGRAM-POINTER.
       01 RP1 TYPEDEF USAGE POINTER TO T1.
       01 RP2 TYPEDEF USAGE POINTER TO T2.
       01 WR1 TYPE RP1.
       01 WR2 TYPE RP2.
       PROCEDURE DIVISION.
           CALL "S14BRU" AS NESTED USING WU
           CALL "S14BRX" AS NESTED USING WX
           CALL "S14BRI" AS NESTED USING WIA
           CALL "S14BRC" AS NESTED USING WCA
           CALL "S14BRD" AS NESTED USING WDP
           CALL "S14BRR" AS NESTED USING WR1
           DISPLAY "BY REFERENCE"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14BRU.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION USING BY REFERENCE P.
           GOBACK.
       END PROGRAM S14BRU.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14BRX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(8).
       PROCEDURE DIVISION USING BY REFERENCE P.
           GOBACK.
       END PROGRAM S14BRX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14BRI.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE OBJECT REFERENCE S14BIA.
       PROCEDURE DIVISION USING BY REFERENCE P.
           GOBACK.
       END PROGRAM S14BRI.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14BRC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE OBJECT REFERENCE S14BCA.
       PROCEDURE DIVISION USING BY REFERENCE P.
           GOBACK.
       END PROGRAM S14BRC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14BRD.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE POINTER.
       PROCEDURE DIVISION USING BY REFERENCE P.
           GOBACK.
       END PROGRAM S14BRD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14BRR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1 TYPEDEF STRONG.
           05 F1 PIC X.
       01 RP1 TYPEDEF USAGE POINTER TO T1.
       LINKAGE SECTION.
       01 P TYPE RP1.
       PROCEDURE DIVISION USING BY REFERENCE P.
           GOBACK.
       END PROGRAM S14BRR.
       END PROGRAM S14BRM.
