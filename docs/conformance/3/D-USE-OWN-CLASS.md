- **D-USE-OWN-CLASS — a USE statement for an exception object names the class that contains it without a REPOSITORY entry.** This entry
  speaks for 2002, 2014 and 2023. "Object-class-name-1 shall be the name of a class specified in the REPOSITORY paragraph"
  (`§2023:14.9.49.3 SR16`; the same of class-name-1 in `§2002:14.8.45.2 SR16` and `§2014:14.9.45.2 SR16`), read alone, refuses
  `USE AFTER EO CX` in a method of class CX whose REPOSITORY paragraph does not name CX. The scope rule for the same names admits it:
  "The object-class-name of an object class referenced within a source element shall be either the name of the containing object
  class definition or declared in the REPOSITORY paragraph of that or a containing source element" (`§2023:8.4.6.4 p1`; `§2002:8.4.5.3 p1` and
  `§2014:8.4.5.3 p1` say it of class-names). The name of the containing definition is declared by that definition, so the
  REPOSITORY paragraph is the place only for the classes that are not the containing one, and Wise Owl COBOL compiles the statement:
  the declarative handles an exception object of class CX. A name that is neither is refused.
  The rule for interface-name-1 (`§2023:14.9.49.3 SR17`) has the same wording, but no USE statement stands in an interface
  definition, whose method prototypes have no procedures, so there an interface is always one the REPOSITORY paragraph names.
  <!-- maintainers: Witnessed by `conformance:cases/14.9.49-USE/use_exception_object_own_class`. -->
