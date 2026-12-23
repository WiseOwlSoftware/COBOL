*>--- conformance-case
*> id: interface-expands-actual-not-declared
*> rules: [SR-12.3.8.3-7, 2002-SR-12.2.7.2-7, 2014-SR-12.3.7.2-7]
*> source-format: free
*> portable: unverified
*>---
*> §2023:12.3.8.3 SR7 (§2014:12.3.7.2 SR7, §2002:12.2.7.2 SR7): interface-name-3, the class and interface-name-4
*> "shall be defined in the same REPOSITORY paragraph where interface-name-2 is defined." I2, a definition of the
*> group, is not declared there: refused, COBOL2240.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I2.
       END INTERFACE I2.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IG USING P1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE P1.
       END INTERFACE IG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IEXPND.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE IG
           INTERFACE IE EXPANDS IG USING I2.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM IEXPND.
