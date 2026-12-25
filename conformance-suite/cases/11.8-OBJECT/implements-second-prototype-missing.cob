      *>--- conformance-case
      *> id: implements-second-prototype-missing
      *> rules: [SR-11.8.3-2, 2014-SR-11.8.2-2, 2002-SR-11.7.2-2,
      *>    GR-9.3.8.2.3-p2, 2014-GR-9.3.8.1.2-p1, 2002-GR-9.3.7.1.2-1]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the conformance
      *>    rules between interfaces are among those the warning
      *>    mechanism checks (§2023:4.2.2)"}
      *> control: implements_two_interfaces_with_every_method
      *> source-format: fixed
      *>---
      *> §2023:11.8.3 SR2 (§2014:11.8.2 SR2, §2002:11.7.2 SR2): "Each
      *> method prototype in each implemented interface shall be such
      *> that the object interface of this class conforms to all
      *> implemented interfaces." I2AP has two method prototypes. The
      *> object has a method for the first and none for the second, so
      *> its interface does not conform to I2AP. Fails if the marked line
      *> is accepted in silence, as by a compiler that looks at the first
      *> prototype of an interface only.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I2AP.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M-ONE.
       PROCEDURE DIVISION.
       END METHOD M-ONE.
       IDENTIFICATION DIVISION.
       METHOD-ID. M-TWO.
       PROCEDURE DIVISION.
       END METHOD M-TWO.
       END INTERFACE I2AP.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I2BP.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M-THREE.
       PROCEDURE DIVISION.
       END METHOD M-THREE.
       END INTERFACE I2BP.
       IDENTIFICATION DIVISION.
       CLASS-ID. C2IP INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE I2AP
           INTERFACE I2BP.
       IDENTIFICATION DIVISION.
<<     OBJECT. IMPLEMENTS I2AP I2BP.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M-ONE.
       PROCEDURE DIVISION.
           DISPLAY "M-ONE".
       END METHOD M-ONE.
       IDENTIFICATION DIVISION.
       METHOD-ID. M-THREE.
       PROCEDURE DIVISION.
           DISPLAY "M-THREE".
       END METHOD M-THREE.
       END OBJECT.
       END CLASS C2IP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P2IP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C2IP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE C2IP.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE C2IP "NEW" RETURNING O
           INVOKE O "M-ONE"
           INVOKE O "M-THREE"
           STOP RUN.
       END PROGRAM P2IP.
