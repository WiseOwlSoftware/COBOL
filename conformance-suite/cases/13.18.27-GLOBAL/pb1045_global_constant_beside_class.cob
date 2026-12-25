*>--- conformance-case
*> id: pb1045_global_constant_beside_class
*> rules: [SR-13.18.27.3-4, 2002-SR-13.16.25.2-4, 2014-GR-13.18.27.3-1,
*>    2014-SR-13.18.27.2-1, 2002-SR-13.16.25.2-1, 2002-GR-13.16.25.3-1]
*> accept: [2002, 2014]
*> source-format: free
*>---
      *> kb/Work PB1045 - ISO §2023:13.18.27.3 SR4 bars the GLOBAL clause in a factory, instance or method
      *> definition, and ONLY there: the screen is per definition, never per compilation group.
      *> RULE §2023:13.18.27.3 SR4: "The GLOBAL clause shall not be specified in a factory definition, an
      *>   instance definition, or a method definition." cite.py --check 13.18.27.3 "The GLOBAL clause
      *>   shall not be specified in a factory definition, an instance definition, or a method
      *>   definition" -> OK §2023:13.18.27.3 SR4
      *> RULE §2023:13.18.27.3 SR1a: "A constant entry." -> OK §2023:13.18.27.3 SR1a (a program's constant
      *>   entry may carry GLOBAL), and §2023:13.18.27.4 GR2: "A statement in a program contained directly or
      *>   indirectly within a program that describes a global name may reference that name without
      *>   describing it again." -> OK §2023:13.18.27.4 GR2
      *> SHAPE: PB1045P declares the GLOBAL constant KG and contains PB1045N; the class PB1045C in the
      *>   same compilation group declares constants WITHOUT the clause in its OBJECT working storage
      *>   (KO) and in its method's local storage (KM).
      *> EXPECTED OUTPUT, DERIVED (a constant-name is "as if literal-1 ... were written where
      *>   constant-name-1 is written", §2023:13.10.4 GR1 -> OK):
      *>   NESTED 7  PB1045N references the container's global constant-name KG.
      *>   OBJECT 5 3  the class's own constants, legal because neither carries GLOBAL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1045P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1045C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 KG CONSTANT IS GLOBAL AS 7.
       01 O USAGE OBJECT REFERENCE PB1045C.
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB1045N".
           INVOKE PB1045C "NEW" RETURNING O.
           INVOKE O "SHOW".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1045N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  KG-E PIC X.
       PROCEDURE DIVISION.
           MOVE KG TO KG-E
           DISPLAY "NESTED " KG-E.
           GOBACK.
       END PROGRAM PB1045N.
       END PROGRAM PB1045P.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1045C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 KO CONSTANT AS 5.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 KM CONSTANT AS 3.
       01  KO-E PIC X.
       01  KM-E PIC X.
       PROCEDURE DIVISION.
           MOVE KO TO KO-E
           MOVE KM TO KM-E
           DISPLAY "OBJECT " KO-E " " KM-E.
       END METHOD SHOW.
       END OBJECT.
       END CLASS PB1045C.
