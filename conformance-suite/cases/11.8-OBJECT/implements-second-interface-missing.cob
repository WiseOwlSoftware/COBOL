      *>--- conformance-case
      *> id: implements-second-interface-missing
      *> rules: [SR-11.8.3-2, 2014-SR-11.8.2-2, 2002-SR-11.7.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: implements_two_interfaces_with_every_method
      *> source-format: fixed
      *>---
      *> §2023:11.8.3 SR2 (§2014:11.8.2 SR2, §2002:11.7.2 SR2): "Each
      *> method prototype in each implemented interface shall be such
      *> that the object interface of this class conforms to all
      *> implemented interfaces." The object implements two interfaces.
      *> It has the methods of the first and not the one of the second,
      *> I2BS. Fails if the marked line is accepted in silence, as by a
      *> compiler that looks at the first interface only.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I2AS.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M-ONE.
       PROCEDURE DIVISION.
       END METHOD M-ONE.
       IDENTIFICATION DIVISION.
       METHOD-ID. M-TWO.
       PROCEDURE DIVISION.
       END METHOD M-TWO.
       END INTERFACE I2AS.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I2BS.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M-THREE.
       PROCEDURE DIVISION.
       END METHOD M-THREE.
       END INTERFACE I2BS.
       IDENTIFICATION DIVISION.
       CLASS-ID. C2IS INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE I2AS
           INTERFACE I2BS.
       IDENTIFICATION DIVISION.
<<     OBJECT. IMPLEMENTS I2AS I2BS.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M-ONE.
       PROCEDURE DIVISION.
           DISPLAY "M-ONE".
       END METHOD M-ONE.
       IDENTIFICATION DIVISION.
       METHOD-ID. M-TWO.
       PROCEDURE DIVISION.
           DISPLAY "M-TWO".
       END METHOD M-TWO.
       END OBJECT.
       END CLASS C2IS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2IS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C2IS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE C2IS.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE C2IS "NEW" RETURNING O
           INVOKE O "M-ONE"
           INVOKE O "M-TWO"
           STOP RUN.
       END PROGRAM P2IS.
