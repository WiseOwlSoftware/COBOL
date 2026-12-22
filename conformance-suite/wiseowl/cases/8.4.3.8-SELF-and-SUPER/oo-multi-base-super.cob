*>--- conformance-case
*> id: oo-multi-base-super
*> rules: [SR-8.4.3.8.3-5, 2002-SR-8.4.2.8.2-5, 2014-SR-8.4.2.8.2-5]
*> source-format: free
*> portable: unverified
*>---
*> ISO 8.4.3.8.3 SR5's OWN subject: "If the INHERITS clause of the containing class definition specifies
*> more than one object-class-name, object-class-name-1 shall be specified" - a bare SUPER is illegal once a
*> class has two superclasses. MBSUP INHERITS FROM MBSBASEA MBSBASEB and its method writes a bare SUPER, so it is
*> refused COBOL8990 (kb/Work PB5580, which implemented multiple class inheritance; 2002 8.4.2.8.2 SR5 is the
*> same rule). The qualified "object-class-name-1 OF SUPER" is the accepted pb5580_multiple_inheritance.
       IDENTIFICATION DIVISION.
       CLASS-ID. MBSUP INHERITS FROM MBSBASEA MBSBASEB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS MBSBASEA
           CLASS MBSBASEB.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GO-UP.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE SUPER "SHOW".
       END METHOD GO-UP.
       END OBJECT.
       END CLASS MBSUP.
       IDENTIFICATION DIVISION.
       CLASS-ID. MBSBASEA.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "A".
       END METHOD SHOW.
       END OBJECT.
       END CLASS MBSBASEA.
       IDENTIFICATION DIVISION.
       CLASS-ID. MBSBASEB.
       END CLASS MBSBASEB.
