// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Frozen;
using System.Collections.Immutable;
using System.Globalization;

namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>One rule of <see cref="EmitDeclarationChecker"/>: its id (every finding's message begins with its rule's id and a colon, such as <c>D7:</c>), what it refuses, and its C# and ECMA-335 clauses.</summary>
internal sealed record EmitDeclarationRule(string Id, string Refuses, string CSharp, string Ecma335);

/// <summary>
/// The declaration half of <see cref="EmitTreeChecker"/>. The declaration node
/// set is narrowed to what the emitter's families declare (sealed and static classes, record structs, constants, fields, constructors of a sealed class, by-value methods, get-only properties, nested
/// types, runtime interfaces, attributes), so most of what C# or the CLI forbids of a declaration cannot be stated at all; <see cref="Rules"/> holds the rest, one row
/// each, and <see cref="PropertyRules"/> names, for every property of every declaration node, the rules that check it or why none is needed. A drift test
/// (<c>EmitDeclarationRulesTests.EveryDeclarationProperty_HasARuleRowOrANoRuleRow</c>) reflects over the nodes and fails on a property with neither, so a property
/// added to a node arrives with its rules; each rule is red on its planted defect (<c>EveryDeclarationRule_IsRedOnItsPlantedDefect</c>).
/// A runtime type is taken as the tree states it: its kind, members and accessibility are the runtime member catalogue's, not the tree's.
/// </summary>
internal static class EmitDeclarationChecker
{
    /// <summary>Every declaration rule, in id order. The B rules are checked on the bodies (<see cref="EmitBodyChecker"/> and <see cref="EmitTreeChecker"/>), the D rules here.</summary>
    public static readonly ImmutableArray<EmitDeclarationRule> Rules =
    [
        new("D1", "two types of the module have one qualified name", "CS0101, CS0102", "II.22.37 (no duplicate TypeDef by name and enclosing type)"),
        new("D2", "a top-level type is private", "CS1527", "II.23.1.15 (a non-nested type is public or not public)"),
        new("D3", "a declared name is no C# identifier (a Unicode letter or _ then letters, digits, connectors, combining marks or format characters, and no keyword)", "CS1001, CS1041", "(C# only: metadata takes any name)"),
        new("D4", "an interface is a generic runtime type (named without its arguments) or listed twice, or a static class lists one", "CS0305, CS0528, CS0714", "II.22.23 (no duplicate InterfaceImpl)"),
        new("D5", "a static class declares an instance field, method or property", "CS0708", "(C# only: metadata has no static class)"),
        new("D6", "two members (a constant, field, property, nested type, or a method name against any other) share a name; a member has its type's name; a method is named get_P for a property P, or get_P or set_P for an auto-implemented property P", "CS0102, CS0542, CS0082", "(C# only)"),
        new("D7", "two methods share a signature (name and parameter types)", "CS0111", "II.22.26 (no duplicate MethodDef by owner, name and signature)"),
        new("D8", "a record struct declares a member its compiler synthesizes (Equals, GetHashCode, ToString, PrintMembers, op_Equality, op_Inequality)", "CS0111", "(C# only: the printer synthesizes them)"),
        new("D9", "a record struct contains itself through its instance fields, directly or as a generic argument", "CS0523", "II.10.7 (a value type's layout is finite)"),
        new("D10", "a declared type (field, parameter, property, method return) holds void (other than a method's return), a by-ref (other than a get-only property's by-reference return, whose variable's type is checked), a generic parameter, a static class, or a generic instance whose definition is no runtime type of its argument count", "CS0670, CS1547, CS0721, CS0722, CS0723, CS0305", "II.23.2.4, II.23.2.10, II.23.2.12 (no void field or parameter; a GENERICINST names its arity)"),
        new("D11", "a value type (a primitive other than string and object, a module record struct, or a runtime value type) carries a nullability annotation, as a declaration's annotation or as a type argument annotated possibly null (NullableType)", "(T? of a value type is Nullable<T>, another type)", "(NullableAttribute applies to references)"),
        new("D12", "two parameters share a name; a default value's type is not the parameter's; a parameter with no default follows one with a default (a parameter array excepted); a parameter array is not the last parameter, is no one-dimensional array, has a default, or is a lambda's; a by-reference parameter is in or out (the node set declares ref only), has a default, is a parameter array, or is a lambda's", "CS0100, CS1750, CS1737, CS0231, CS0225, CS1751, CS1741, CS1611", "II.22.33 (Param sequence), II.22.9 (the default's type is the parameter's), II.21 (ParamArrayAttribute marks the last parameter), II.23.2.10 (a BYREF Param)"),
        new("D13", "a constant is not a non-null bool, char, integer up to 64 bits, float, double or string", "CS0283, CS0133", "II.22.9 (a Constant is a primitive, a string or a null class)"),
        new("D14", "a field, property, method return or parameter type names a module type less accessible than the member", "CS0050, CS0051, CS0052, CS0053", "(C# only)"),
        new("D15", "an attribute's constructor is no runtime type's, its positional arguments differ in count or type from the constructor's parameters, an argument is no constant of an attribute argument type (bool, char, an integer up to 64 bits, float, double, string, a runtime enum) nor a one-dimensional array of such constants, or an attribute stands on a lambda's parameter", "CS1729, CS1503, CS0182", "II.23.3 (the custom attribute blob's FixedArgs follow the constructor's signature; an argument is an elem or an SZARRAY of elems)"),
        new("D16", "an explicit implementation names an interface that neither the type lists nor a listed interface inherits, or a member that interface does not declare with that name and signature, is static or has an access of its own, or repeats another's", "CS0540, CS0539, CS0106, CS0111", "II.22.27 (a MethodImpl names a method of an interface the type implements; the body is private virtual final)"),
        new("D17", "a listed interface (or one it inherits) declares an abstract member the type implements neither explicitly nor by a public instance member of the same name and signature, or declares a setter a get-only property cannot implement", "CS0535, CS0737, CS0738", "II.12.2 (a class implements every virtual abstract member of every interface it names)"),
        new("D18", "a field's initializer is not of the field's type, or names this, a parameter or a local (an initializer runs before any instance member exists), or is an instance field's in a record struct (the node set declares no constructor to run it)", "CS0029, CS0236, CS0103, CS8983", "II.10.5.3 (a type initializer or an instance constructor runs the initializers)"),
        new("D19", "a constructor stands in a static class, or in a record struct other than as its one public constructor of no parameters, or two constructors of a type take the same parameter types", "CS0710, CS8958, CS0111", "II.10.5.1 (an instance constructor), II.22.26 (no duplicate MethodDef by owner, name and signature)"),
        new("D20", "a readonly method is static or a member of a type that is no record struct, or its body stores to an instance field of its type through this, calls the setter of one of its type's auto-implemented properties through this, or calls an instance method of its type through this that is not readonly", "CS8657, CS0106, CS1604, CS1605, CS8656", "II.13.1 (a value type's instance method receives this as a managed pointer: a readonly one writes nothing through it)"),
        new("D21", "a method is abstract in a type that is no interface, or an interface's method is not abstract, is static, is not public, has a statement in its body, has an explicit interface, or is readonly, or an interface declares an instance field, property, auto-implemented property or constructor, or one that states what it conforms to (a class interface) extends another; a type lists a type that is no interface (a module type of another kind; a name the module declares no type of is the shape walker's); a method that hides an inherited one is no interface's", "CS0500, CS0501, CS0531, CS0525, CS0526, CS0535, CS0246 (an interface is its own contract)", "II.10.1.4 (an interface type has no instance fields), II.15.4.2.2 (an abstract method is virtual, of an abstract type, and has no body)"),
        new("D22", "a type states a base type that is no class (a value type, an interface, a sealed or static class, or an array), or that is the type itself or derives from it, or a type that is no class states one; a class that lists a module interface leaves an abstract member of it, or of an interface it inherits, unimplemented by a public instance method of its name and signature", "CS0509, CS0527, CS0146, CS0535", "II.10.1.1 (a type extends one class and no cycle of extension is admitted), II.12.2 (a class implements every virtual member of its interfaces)"),
        new("D23", "a virtual slot (virtual, override, sealed override) is no instance method or getter of a class, or is private, explicit, readonly or hiding; a virtual slot stands in a sealed class; an override names no virtual, non-final method of a proper base class of its name, parameters and access, or returns a type that is neither the overridden one nor a class derived from it; a member that is no override names an overridden one; a member of a type that is no class is protected; a constructor of a class with a base states no base call, a constructor of one without states one, or a base call names a constructor of another type; a class with a base and no constructor derives from one with no accessible parameterless constructor", "CS0506, CS0507, CS0508, CS0115, CS0549, CS0621, CS0666, CS0239, CS1729", "II.10.3 (overriding: a virtual method of a base class, the same signature, an access no narrower than family, a final method not overridden), II.10.3.4 (a covariant return through a MethodImpl), II.10.5.1 (an instance constructor calls a base constructor)"),
        new("D24", "a type declares two type initializers, or an interface declares one", "CS0111", "II.10.5.3 (a type has at most one type initializer, .cctor)"),
        new("B1", "a body names a member of a module type that the type does not declare with that shape (a field by name, type and staticness, a method or getter by exact signature, a property, a constructor by its parameter types: a declared one, or the parameterless one of a sealed class or record struct that declares none, and none of a static class), reads a constant through a field reference, or stores to a readonly field outside a constructor of its type through this, or takes its address by ref or out", "CS0117, CS1061, CS1729, CS0191, CS0198, CS0712, CS0266", "II.22.25, II.22.38 (a MemberRef resolves), II.16.1.2 (initonly)"),
        new("B2", "an implicit conversion stands anywhere other than the value of a typed target (a store, a local's initializer, a method's return, an array element, a member initializer), where C# would not apply the conversion the tree states: it would type the operand by its own type (an int multiply, another overload), or names an explicit operator (op_Explicit), which C# applies only to a cast", "(C# only: an implicit conversion prints as its operand)", "(C# only: conv, box and op_Implicit are explicit in IL)"),
        new("B3", "a call of a params method passes the last argument as an array initializer whose element type is not the parameter's element (T of T[], ReadOnlySpan<T> or Span<T>), or the parameter is no params-shaped type", "CS1503, CS1061", "II.22.11 (a ParamArray custom attribute marks the last parameter), III.3.19 (call arguments match the signature)"),
        new("B4", "a lambda's delegate type is no runtime delegate, its parameters are not the delegate's Invoke parameters, or its returned value is not of the delegate's return type (a lambda of a void delegate returns a value, one of another returns none), by the runtime's metadata", "CS1593, CS1661, CS1662, CS8030, CS0029", "II.14.6 (a delegate's Invoke states the signature of the method it binds)"),
        new("B5", "a method group converted to a delegate names an instance or generic method, its delegate type is no runtime delegate, or the method's parameters and return are not the delegate's Invoke signature, by the runtime's metadata", "CS0123, CS0407, CS0120", "II.14.6 (a delegate binds a method of its Invoke signature), III.4.21 (newobj of a delegate over ldftn)"),
        new("B6", "a try has neither a catch nor a finally; a catch type is not the class Exception or one derived from it, by the runtime's metadata; a catch follows an earlier catch with no filter of its type or a base of it; or a rethrow (throw;) stands outside every catch body, or in a finally nearer to it than any catch", "CS1524, CS0155, CS0160, CS0156, CS0724", "II.19 (a catch handler names a class; rethrow), III.4.24 (rethrow is permitted only in the body of a catch handler)"),
        new("B7", "a switch section names no case value, or a case value appears in two sections of one switch; a string switch's value is the null literal, its constant case no non-null string, or its guard no bool or a constant expression", "CS1513, CS0152, CS0029, CS8120, CS8119", "III.3.66 (a switch's jump table names one target per value)"),
        new("B8", "a label's name is no C# identifier, or two labels of one body share a name", "CS1002, CS0140, CS0158", "none: IL branches to offsets, not names"),
        new("B9", "a null test's operand is of no reference type (a value type, a generic parameter, a by-ref, or a module type the module does not declare), or no value (the null literal, a lambda, a method group)", "CS0037, CS8117, CS0837", "III.3.18 (brfalse tests an object reference)"),
        new("B10", "a span of constants (a collection expression typed ReadOnlySpan<T>) holds an element that is no constant of its element type, or its element type is no primitive integral type", "CS0029", "II.16.3.2 (a field's initial data in the assembly's data section, which a span is read over: constant bytes)"),
        new("B11", "an expression statement or a for's step is no assignment, call, increment, decrement, await or object creation (a load, a getter call, an operator, a conversion)", "CS0201", "none: IL discards or leaves a value on the stack; only the C# statement grammar refuses it"),
        new("B12", "a by-reference return (a get-only property of a ByRefType) returns no ref of a place, or a place that ends with the call: a local, a parameter, this, a field of a value that is no object, or the variable of a by-reference value other than a call of no by-reference argument", "CS8156, CS8168, CS8166, CS8170, CS8157", "none: the CLI does not verify a returned managed pointer; a pointer to a local or argument is invalid after the return"),
        new("B13", "a type pattern tests a value of no reference type (a value type, a generic parameter, a by-ref, or a module type the module does not declare), or tests for a type that is no reference type an object can be an instance of (a value type, a static class, void, a nullable annotation)", "CS8121, CS8116", "III.4.6 (isinst tests an object reference against a class or interface)"),
        new("B14", "the temporary that holds a value (a ValuePlace) is used other than by its read-only address: it is loaded, stored to, or taken by ref or out", "CS0131, CS1510", "none: IL spills the value to a local of its own, whose writes no reader sees"),
        new("B15", "a local function is declared twice, two of one block share a name, or its name is no C# identifier; a call names one no enclosing block declares, or not by its declared name and return; its body reads a local of the enclosing body declared after it, or uses this of a record struct; or a call stands where a local its callee reads, directly or through the local functions it calls, is not definitely assigned", "CS0128, CS1002, CS0103, CS0841, CS1673, CS0165", "none: Roslyn lowers a local function to a method of its type and its captures to a display class, which the IL emitters do not reproduce: they refuse the node"),
        new("B16", "a var pattern (VarPattern) has no designation, or stands other than as the whole pattern of a pattern test (IsPattern): inside a conjunction, a disjunction, a property subpattern or a switch arm", "CS0103", "none: Roslyn stores the subject into the designation's local, stloc, and the always-true test drops its branch, as the IL emitter does"),
        new("B17", "a base call (Call.IsBaseCall) has a receiver other than this, stands in a lambda or in no declared type, or names a method of a type that is no proper base class of the enclosing type, or an abstract one", "CS0205, CS1511", "III.3.19 (call: the named method, never an override, on the object of a base class)"),
        new("B18", "a typeof (TypeOf) names a by-reference type, a nullable-annotated type or a generic parameter", "CS8639, CS1547", "III.4.17 (ldtoken of a type token), II.23.2.12 (a Type of a TypeSpec)"),
        new("B19", "the enclosing method's parameter (EnclosingParamPlace) stands outside the body of a local function, names no parameter of the enclosing method by its index, name and type, or names one passed by reference", "CS0103, CS1628", "none: the IL emitters hold a captured parameter in the body's frame, copied at the method's entry, and refuse a by-reference one"),
        new("B20", "an omitted argument (OmittedArgument) stands other than as an argument of a call or construction, or its parameter declares no default, or it states a type other than the parameter's", "CS7036, CS1503", "II.22.9 (the parameter's default is a Constant row of its Param, which the caller pushes: the callee has none of its own)"),
        new("B21", "a closure environment captures a parameter (CapturedParameter) the body does not have, or names or types it otherwise than the parameter, or captures a by-reference parameter or one parameter twice; or the body reads a captured parameter as the parameter inside the environment's scope rather than through the environment", "CS1628, CS0103", "II.10.1.3 (the parameter is copied into a field of the nested display class when the environment is made; a lambda's method reads the field, the one variable the body writes)"),
        new("B22", "two variables (locals, catch, out, pattern and captured variables, parameters of the body or of a lambda or local function in it) of one name have overlapping scopes in one function: both in one declaration space, or one in a space nested in the other's, whichever is declared first; or a lambda or local function names a variable of the function around it where a variable of its own of that name is in scope. A StatementScope's body and an environment's scope print among the enclosing block's statements, so they are no declaration space of their own", "CS0128, CS0136, CS0841", "none: IL addresses a local by its index and a parameter by its sequence; the names are the C# printer's and the PDB's"),
        new("B23", "a call's receiver is the address (AddressOf) of a value of a reference type: the member is reached through the reference, the value itself", "none: the C# printer writes the receiver's place, so C# reaches the member through the reference whatever the tree says", "III.4.19 (callvirt and call take the object reference, not a managed pointer to the variable that holds it; the CLR reads the pointer as the object and fails at run time)"),
        new("B24", "a character area (the runtime's CharacterArea, the storage of a REDEFINES class with no cell) is loaded as a value", "none: C# copies the struct, and the copy shares the characters a later store writes in place", "none: IL copies it as C# does"),
        new("B25", "a struct's instance method that is not readonly is called on storage the body may not write: an in parameter, a readonly field outside its constructor, or a field of value type in one", "none: C# calls it on a copy of the struct, and what the method stores is lost with the copy", "none: IL calls it on the storage itself, which the method then changes"),
        new("B26", "a shift's count is no constant from 0 to the width of the left operand less one", "none: C# masks the count to the operand's width (ECMA-334 12.11)", "III.3.58, III.3.59 (the result of a greater count is unspecified)"),
    ];

    /// <summary>For every property of every declaration node and of the member references a body's calls carry (<c>Node.Property</c>): the ids of the rules that check it, or <c>none: why</c>.</summary>
    public static readonly FrozenDictionary<string, string> PropertyRules = new Dictionary<string, string>(StringComparer.Ordinal)
    {
        ["ModuleDecl.Name"] = "none: the output assembly's name, which the driver chooses; no printer spells it in a declaration",
        ["ModuleDecl.Types"] = "D1 D2",
        ["ModuleDecl.AssemblyAttributes"] = "D15",
        ["ModuleDecl.Namespace"] = "none: the namespace the driver derives from the assembly name (ModuleNamespace), which no node spells; every type reference names its type by the module or the runtime",
        ["ModuleDecl.Imports"] = "none: name lookup for the C# printer's text and a PDB's import scope; a node names every type it uses exactly",
        ["ImportDecl.Namespace"] = "none: a namespace of the runtime or the base library the C# text names types from; it declares nothing",
        ["ImportDecl.Alias"] = "none: a C# name for one imported type, which only the C# printer's text spells",
        ["ImportDecl.Type"] = "none: the type an alias names, of another assembly the repository references; it declares nothing",
        ["TypeDecl.Name"] = "D1 D3 D6",
        ["TypeDecl.Kind"] = "D5 D8 D9 D10",
        ["TypeDecl.Visibility"] = "D2 D14",
        ["TypeDecl.Interfaces"] = "D4 D21 D22",
        ["TypeDecl.BaseType"] = "D22",
        ["TypeDecl.Members"] = "D1 D5 D6 D7 D9 D17 D24 B1",
        ["TypeDecl.Attributes"] = "D15",
        ["ConstDecl.Name"] = "D3 D6",
        ["ConstDecl.Visibility"] = "none: a constant's type is a primitive (D13), which no member is less accessible than",
        ["ConstDecl.Value"] = "D13 B1",
        ["FieldDecl.Name"] = "D3 D6 B1",
        ["FieldDecl.Type"] = "D9 D10 D14 B1",
        ["FieldDecl.Nullability"] = "D11",
        ["FieldDecl.IsStatic"] = "D5 B1",
        ["FieldDecl.IsReadOnly"] = "B1",
        ["FieldDecl.Initializer"] = "D18 B1 B2",
        // the member references a body's calls carry: a reference to a module member is checked against its declaration (B1); the call's argument rule is B2
        ["MethodRef.DeclaringType"] = "B1 B23",
        ["MethodRef.Name"] = "B1 B2",
        ["MethodRef.ParameterTypes"] = "B1 B3",
        ["MethodRef.ReturnType"] = "B1",
        ["MethodRef.IsStatic"] = "B1 B5",
        ["MethodRef.GenericArity"] = "none: the call's own check (type arguments given as the arity states), not a declaration rule",
        ["MethodRef.Role"] = "none: presentation for the C# printer (accessor, init accessor, operator); no declaration states it",
        ["MethodRef.Defaults"] = "B20",
        ["MethodRef.IsParams"] = "B3",
        ["CtorRef.DeclaringType"] = "B1",
        ["CtorRef.ParameterTypes"] = "B1 B3",
        ["CtorRef.Defaults"] = "B20",
        ["CapturedParameter.Index"] = "B21",
        ["CapturedParameter.Variable"] = "B21",
        ["CtorRef.IsParams"] = "B3",
        ["FieldDecl.Visibility"] = "D14",
        ["FieldDecl.Attributes"] = "D15",
        ["ConstructorDecl.Parameters"] = "D10 D12 D14 D19 B1",
        ["ConstructorDecl.Visibility"] = "D14 D19",
        ["ConstructorDecl.Body"] = "none: checked as the body of an instance method of no return (EmitBodyChecker), the one body that may store its type's readonly instance fields through this (B1)",
        ["MethodDecl.Name"] = "D3 D6 D7 B1",
        ["MethodDecl.Parameters"] = "D7 D12 B1",
        ["MethodDecl.Return"] = "D10 D14 B1 B2",
        ["MethodDecl.ReturnNullability"] = "D11",
        ["MethodDecl.IsStatic"] = "D5 B1",
        ["MethodDecl.Visibility"] = "D14",
        ["MethodDecl.Body"] = "B1 B2 B3 B4 B5 B6 B7 B8 B9 B10 B11 B13 B14 B15 B16 B17 B18 B19 B20 B21 B24 B25 B26 D20",
        ["MethodDecl.Attributes"] = "D15",
        ["MethodDecl.ExplicitInterface"] = "D4 D16 D17",
        ["MethodDecl.ReturnAttributes"] = "D15",
        ["MethodDecl.IsReadOnly"] = "D20 B25",
        ["MethodDecl.Slot"] = "D21 D23",
        ["MethodDecl.Overridden"] = "D23",
        ["PropertyDecl.Slot"] = "D23",
        ["PropertyDecl.Overridden"] = "D23",
        ["PropertyDecl.HidesInherited"] = "D23",
        ["ConstructorDecl.Base"] = "D23 B1",
        ["BaseConstructorCall.Ctor"] = "D23 B1",
        ["BaseConstructorCall.Args"] = "D23 B1 B2",
        ["MethodDecl.HidesInherited"] = "D21 D23",
        ["ParameterDecl.Name"] = "D3 D12 B22",
        ["ParameterDecl.Type"] = "D10 D12 D14 B4",
        ["ParameterDecl.Nullability"] = "D11",
        ["ParameterDecl.DefaultValue"] = "D12",
        ["ParameterDecl.IsParams"] = "D12",
        ["ParameterDecl.RefKind"] = "D7 D12 D16 B1 B25",
        ["ParameterDecl.Attributes"] = "D15",
        ["AutoPropertyDecl.Name"] = "D3 D6 D8 B1",
        ["AutoPropertyDecl.Type"] = "D9 D10 D14 B1",
        ["AutoPropertyDecl.Nullability"] = "D11",
        ["AutoPropertyDecl.IsStatic"] = "D5 D9 B1",
        ["AutoPropertyDecl.Visibility"] = "D14",
        ["PropertyDecl.Name"] = "D3 D6 B1",
        ["PropertyDecl.Type"] = "D10 D14 B1 B2 B12",
        ["PropertyDecl.Nullability"] = "D11",
        ["PropertyDecl.IsStatic"] = "D5 B1",
        ["PropertyDecl.Visibility"] = "D14",
        ["PropertyDecl.ExplicitInterface"] = "D4 D16 D17",
        ["PropertyDecl.Getter"] = "none: checked as the body of get_<Name> (EmitBodyChecker), of no parameters, returning the property's type",
        ["AttributeUse.Ctor"] = "D15",
        ["AttributeUse.PositionalArgs"] = "D15",
        ["AttributeUse.NamedArgs"] = "D15",
        ["NamedArg.Name"] = "D3",
        ["NamedArg.IsField"] = "none: the attribute type's fields and properties are the runtime catalogue's, not the tree's",
        ["NamedArg.Value"] = "D15",
        // the trivia every member carries: presentation for the C# printer alone
        ["TypeDecl.Comments"] = "none: trivia the C# printer prints beside the member; no metadata or IL states it",
        ["TypeDecl.BlankLinesBefore"] = "none: trivia, the blank lines the C# printer writes before the member; no metadata or IL states it",
        ["ConstDecl.Comments"] = "none: trivia the C# printer prints beside the member; no metadata or IL states it",
        ["ConstDecl.BlankLinesBefore"] = "none: trivia, the blank lines the C# printer writes before the member; no metadata or IL states it",
        ["FieldDecl.Comments"] = "none: trivia the C# printer prints beside the member; no metadata or IL states it",
        ["FieldDecl.BlankLinesBefore"] = "none: trivia, the blank lines the C# printer writes before the member; no metadata or IL states it",
        ["MethodDecl.Comments"] = "none: trivia the C# printer prints beside the member; no metadata or IL states it",
        ["MethodDecl.BlankLinesBefore"] = "none: trivia, the blank lines the C# printer writes before the member; no metadata or IL states it",
        ["StaticConstructorDecl.Body"] = "none: checked as the body of a static method of no parameters and no return (EmitBodyChecker)",
        ["StaticConstructorDecl.Comments"] = "none: trivia the C# printer prints beside the member; no metadata or IL states it",
        ["StaticConstructorDecl.BlankLinesBefore"] = "none: trivia, the blank lines the C# printer writes before the member; no metadata or IL states it",
        ["ConstructorDecl.Comments"] = "none: trivia the C# printer prints beside the member; no metadata or IL states it",
        ["ConstructorDecl.BlankLinesBefore"] = "none: trivia, the blank lines the C# printer writes before the member; no metadata or IL states it",
        ["PropertyDecl.Comments"] = "none: trivia the C# printer prints beside the member; no metadata or IL states it",
        ["PropertyDecl.BlankLinesBefore"] = "none: trivia, the blank lines the C# printer writes before the member; no metadata or IL states it",
        ["AutoPropertyDecl.Comments"] = "none: trivia the C# printer prints beside the member; no metadata or IL states it",
        ["AutoPropertyDecl.BlankLinesBefore"] = "none: trivia, the blank lines the C# printer writes before the member; no metadata or IL states it",
    }.ToFrozenDictionary(StringComparer.Ordinal);

    /// <summary>The members a record struct's compiler synthesizes, which none of its declared members may be named.</summary>
    private static readonly FrozenSet<string> RecordSynthesized =
        FrozenSet.ToFrozenSet(["Equals", "GetHashCode", "ToString", "PrintMembers", "op_Equality", "op_Inequality"], StringComparer.Ordinal);

    /// <summary>The C# reserved keywords (ECMA-334 clause 6.4.4), which no declared name may be: the printer prints names verbatim.</summary>
    private static readonly FrozenSet<string> Keywords = FrozenSet.ToFrozenSet(
    [
        "abstract", "as", "base", "bool", "break", "byte", "case", "catch", "char", "checked", "class", "const", "continue", "decimal", "default", "delegate", "do",
        "double", "else", "enum", "event", "explicit", "extern", "false", "finally", "fixed", "float", "for", "foreach", "goto", "if", "implicit", "in", "int",
        "interface", "internal", "is", "lock", "long", "namespace", "new", "null", "object", "operator", "out", "override", "params", "private", "protected",
        "public", "readonly", "ref", "return", "sbyte", "sealed", "short", "sizeof", "stackalloc", "static", "string", "struct", "switch", "this", "throw", "true",
        "try", "typeof", "uint", "ulong", "unchecked", "unsafe", "ushort", "using", "virtual", "void", "volatile", "while",
    ], StringComparer.Ordinal);

    internal static void Check(DeclaredTypes types, ModuleDecl module, List<EmitTreeFinding> findings)
    {
        foreach (var top in module.Types)
            if (top.Visibility == Visibility.Private) findings.Add(new(top.Origin, null, top.Name, "D2: a top-level type is private"));
        Attributes(module.AssemblyAttributes, findings, "module " + module.Name);
        foreach (var (qualified, type) in types) new TypeRules(types.In(qualified), findings, qualified, type).Run();
    }

    /// <summary>The getter of <paramref name="property"/> as the method it is: <c>get_Name</c>, no parameters, the property's type, staticness and visibility.</summary>
    internal static MethodDecl Getter(PropertyDecl property) =>
        new(property.GetterName, [], property.Type, property.Nullability, property.IsStatic, property.Visibility, property.Getter, []) { Origin = property.Origin };

    /// <summary>The two accessors of an auto-implemented property as the methods they are to a body: <c>get_Name()</c> returning its type and
    /// <c>set_Name(T value)</c> returning nothing, with its staticness and visibility. Their bodies are the printer's (C# makes them), so they carry none.</summary>
    internal static IEnumerable<MethodDecl> Accessors(AutoPropertyDecl property)
    {
        yield return new(property.GetterName, [], property.Type, property.Nullability, property.IsStatic, property.Visibility, new Block([]), []) { Origin = property.Origin };
        yield return new(property.SetterName, [new ParameterDecl("value", property.Type, property.Nullability, null) { Origin = property.Origin }], new PrimitiveType(Primitive.Void),
            Nullability.Oblivious, property.IsStatic, property.Visibility, new Block([]), []) { Origin = property.Origin };
    }

    /// <summary>Whether <paramref name="ancestor"/> is a proper base class of <paramref name="type"/> (rules B17, D23): the module classes of its base chain, then the runtime class that ends
    /// it and the runtime classes that class derives from, by the runtime's metadata (<see cref="RuntimeClassMembers"/>). Null when the chain reaches a class the module only
    /// names (an OO class of another assembly, EmitModule.OoTypes) before it answers: Roslyn reads that class, and the IL emitter refuses a module that names one.</summary>
    internal static bool? IsProperBase(DeclaredTypes types, TypeDecl type, EmitType ancestor)
    {
        int steps = 0;
        for (var up = type.BaseType; up is not null && steps++ <= types.Count;)
        {
            if (EmitTypeText.Same(up, ancestor)) return true;
            if (up is RuntimeType runtime) return ancestor is RuntimeType a && RuntimeClassMembers.DerivesFrom(runtime.Type, a.Type);
            if (up is not ModuleType m || !types.TryGetValue(m.QualifiedName, out var decl)) return up is ModuleType ? null : false;
            up = decl.BaseType;
        }
        return false;
    }

    /// <summary>Whether a value of <paramref name="type"/> converts to <paramref name="target"/> by an implicit reference conversion (a covariant return, D23; ECMA-334 clause
    /// 10.2.8): to <c>object</c>; a class to a base class or to an interface it or a base implements; an interface to an interface it inherits; a runtime type by the runtime's
    /// metadata. Null where the answer lies in a type the module only names (an OO class or interface of another assembly, EmitModule.OoTypes).</summary>
    internal static bool? ConvertsByReference(DeclaredTypes types, EmitType type, EmitType target)
    {
        if (EmitTypeText.Same(type, target) || EmitTypeText.Is(target, Primitive.Object)) return true;
        if (type is RuntimeType r) return target is RuntimeType t && RuntimeClassMembers.ConvertsByReference(r.Type, t.Type);
        if (type is not ModuleType m) return false;
        bool unknown = false;
        var seen = new HashSet<string>(StringComparer.Ordinal);
        bool Reaches(EmitType at)
        {
            if (EmitTypeText.Same(at, target)) return true;
            if (at is RuntimeType runtime) return target is RuntimeType t && RuntimeClassMembers.ConvertsByReference(runtime.Type, t.Type);
            if (at is not ModuleType module || !seen.Add(module.QualifiedName)) return false;
            if (!types.TryGetValue(module.QualifiedName, out var decl)) { unknown = true; return false; }
            return decl.Interfaces.Any(Reaches) || (decl.BaseType is { } up && Reaches(up));
        }
        return Reaches(m) ? true : unknown ? null : false;
    }

    /// <summary>The access of the virtual, non-final method <paramref name="method"/> names, as an override states it (<see cref="Overridable.Access"/> null when it names no method
    /// that may be overridden): a module class's virtual slot or override, or a runtime class's virtual member (a runtime <c>protected internal</c> member is overridden as
    /// protected from this assembly). Unknown (<see cref="Overridable.Known"/> false) for a method of a class the module only names, or one its text members may declare.</summary>
    internal static Overridable OverridableAccess(DeclaredTypes types, MethodRef method)
    {
        if (method.DeclaringType is ModuleType m)
        {
            if (!types.TryGetValue(m.QualifiedName, out var decl)) return new(false, null);
            bool Matches(string name, IEnumerable<EmitType> parameters) => name == method.Name
                && parameters.Select(t => EmitTypeText.Format(t, TypeTextParts.Dump)).SequenceEqual(method.ParameterTypes.Select(t => EmitTypeText.Format(t, TypeTextParts.Dump)));
            // an explicit implementation is its interface's member, never the slot of the same name beside it
            if (decl.Methods.FirstOrDefault(x => x.ExplicitInterface is null && Matches(x.Name, x.Parameters.Select(p => p.SignatureType))) is { } declared)
                return new(true, declared.Slot is MethodSlot.Virtual or MethodSlot.Override ? declared.Visibility : null);
            if (decl.Properties.FirstOrDefault(x => Matches(x.GetterName, [])) is { } property)
                return new(true, property.Slot is MethodSlot.Virtual or MethodSlot.Override ? property.Visibility : null);
            return new(true, null);   // the type declares every member as a node: it has none of this name to override
        }
        return new(true, method.DeclaringType is RuntimeType r ? RuntimeClassMembers.OverridableAccess(r.Type, method.Name, [.. method.ParameterTypes.Select(t => EmitTypeText.Format(t, TypeTextParts.Shape))]) : null);
    }

    /// <summary>What <see cref="OverridableAccess"/> knows of an overridden method: whether the checker can see its declaration, and its access when it may be overridden.</summary>
    internal readonly record struct Overridable(bool Known, Visibility? Access);

    /// <summary>Whether the class <paramref name="baseType"/> has a constructor of no parameters a derived class may call: a module class that declares none or one, or a runtime class
    /// with a public or protected one.</summary>
    internal static bool HasParameterlessConstructor(DeclaredTypes types, EmitType baseType) => baseType switch
    {
        // a class the module only names (EmitModule.OoTypes) is Roslyn's to read
        ModuleType m => !types.TryGetValue(m.QualifiedName, out var decl) || decl.Constructors.IsEmpty || decl.Constructors.Any(c => c.Parameters.IsEmpty && c.Visibility != Visibility.Private),
        RuntimeType r => RuntimeClassMembers.HasParameterlessConstructor(r.Type),
        _ => false,
    };

    /// <summary>A type initializer as the method it is to a body: <c>.cctor</c>, a static method of no parameters and no return.</summary>
    internal static MethodDecl AsMethod(StaticConstructorDecl initializer) =>
        new(StaticConstructorDecl.MetadataName, [], new PrimitiveType(Primitive.Void), Nullability.Oblivious, true, Visibility.Private, initializer.Body, []) { Origin = initializer.Origin };

    /// <summary>A constructor as the method it is to a body: <c>.ctor</c>, its parameters, no return, an instance method of the constructor's visibility.</summary>
    internal static MethodDecl AsMethod(ConstructorDecl ctor) =>
        new(ConstructorDecl.MetadataName, ctor.Parameters, new PrimitiveType(Primitive.Void), Nullability.Oblivious, false, ctor.Visibility, ctor.Body, []) { Origin = ctor.Origin };

    /// <summary>A method's overload identity: name and parameter types, a by-reference parameter's as its <see cref="ParameterDecl.SignatureType"/> (C# overloads <c>M(long)</c> and
    /// <c>M(ref long)</c>, and the metadata signatures differ).</summary>
    internal static string Signature(string name, IEnumerable<EmitType> parameterTypes) => $"{name}({string.Join(", ", parameterTypes.Select(t => EmitTypeText.Format(t)))})";

    /// <summary>D3, D10, D11 and D12 over one parameter list (a method's or a lambda's): each name, type and annotation, distinct names, default types, defaults
    /// trailing, and a by-reference parameter's form; D15 over each parameter's attributes. A method's parameter types are also held to its accessibility (D14,
    /// <see cref="TypeRules"/>). A lambda's list (<paramref name="ofLambda"/>) takes no by-reference parameter and no attribute: a lambda's parameters are its delegate's
    /// (B4), and the node set anchors no attribute on the method a printer makes of it.</summary>
    internal static void Parameters(IReadOnlyDictionary<string, TypeDecl> types, ImmutableArray<ParameterDecl> parameters, List<EmitTreeFinding> findings, string where, bool ofLambda = false)
    {
        var names = new HashSet<string>(StringComparer.Ordinal);
        bool defaulted = false;
        foreach (var p in parameters)
        {
            Name(p, p.Name, findings, where);
            if (ShapeProblem(types, p.Type, top: true, isReturn: false) is { } problem)
                findings.Add(new(p.Origin, null, where, $"D10: the parameter '{p.Name}' {EmitTypeText.Format(p.Type)} {problem}"));
            if (p.Nullability != Nullability.Oblivious && IsValueType(types, p.Type))
                findings.Add(new(p.Origin, null, where, $"D11: the parameter '{p.Name}' {EmitTypeText.Format(p.Type)} is a value type with a nullability annotation"));
            if (NullableValueArgument(types, p.Type) is { } annotated)
                findings.Add(new(p.Origin, null, where, NullableValueArgumentMessage(annotated, $"the parameter '{p.Name}' {EmitTypeText.Format(p.Type)}")));
            if (!names.Add(p.Name)) findings.Add(new(p.Origin, null, where, $"D12: two parameters are named '{p.Name}'"));
            if (p.DefaultValue is { } value)
            {
                defaulted = true;
                if (!EmitTypeText.Same(value.ConstantType, p.Type))
                    findings.Add(new(p.Origin, null, where, $"D12: parameter '{p.Name}' of {EmitTypeText.Format(p.Type)} has a default of {EmitTypeText.Format(value.ConstantType)}"));
            }
            else if (defaulted && !p.IsParams) findings.Add(new(p.Origin, null, where, $"D12: parameter '{p.Name}' has no default but follows one that has"));
            // a parameter array: the last parameter (CS0231), a one-dimensional array (CS0225), with no default (CS1751)
            if (p.IsParams)
            {
                if (!ReferenceEquals(p, parameters[^1])) findings.Add(new(p.Origin, null, where, $"D12: the parameter array '{p.Name}' is not the last parameter"));
                if (p.Type is not ArrayType) findings.Add(new(p.Origin, null, where, $"D12: the parameter array '{p.Name}' {EmitTypeText.Format(p.Type)} is no one-dimensional array"));
                if (p.DefaultValue is not null) findings.Add(new(p.Origin, null, where, $"D12: the parameter array '{p.Name}' has a default"));
            }
            // a by-reference parameter: ref, or out (whose definite assignment the body checker holds at every return, CS0177, and before every read,
            // CS0269; an in parameter no family declares), with no default (CS1741) and no parameter array (CS1611), and never a lambda's (its delegate's Invoke states it)
            if (p.RefKind != EmitRefKind.None)
            {
                if (p.RefKind is not (EmitRefKind.Ref or EmitRefKind.Out)) findings.Add(new(p.Origin, null, where, $"D12: the parameter '{p.Name}' is {p.RefKind.ToString().ToLowerInvariant()}, and the node set declares a by-reference parameter as ref or out only"));   // not a COBOL word: a C# parameter modifier (EmitRefKind) in a checker message
                if (p.DefaultValue is not null) findings.Add(new(p.Origin, null, where, $"D12: the by-reference parameter '{p.Name}' has a default"));
                if (p.IsParams) findings.Add(new(p.Origin, null, where, $"D12: the by-reference parameter '{p.Name}' is a parameter array"));
                if (ofLambda) findings.Add(new(p.Origin, null, where, $"D12: the lambda's parameter '{p.Name}' is by reference"));
            }
            if (ofLambda && !p.Attributes.IsDefaultOrEmpty) findings.Add(new(p.Origin, null, where, $"D15: the lambda's parameter '{p.Name}' carries an attribute"));
            else Attributes(p.Attributes, findings, where + "(" + p.Name + ")");
        }
    }

    /// <summary>D15 over one attribute list.</summary>
    private static void Attributes(ImmutableArray<AttributeUse> attributes, List<EmitTreeFinding> findings, string where)
    {
        if (attributes.IsDefault) return;
        foreach (var a in attributes)
        {
            void Report(string message) => findings.Add(new(a.Origin, null, where, "D15: " + message));
            string attribute = EmitTypeText.Format(a.Ctor.DeclaringType);
            if (a.Ctor.DeclaringType is not (RuntimeType or GenericInstance { Definition: RuntimeType })) Report($"the attribute {attribute} is no runtime type (the module declares no attribute class)");
            if (a.PositionalArgs.Length != a.Ctor.ParameterTypes.Length)
                Report($"the attribute {attribute} takes {a.Ctor.ParameterTypes.Length} positional argument(s), {a.PositionalArgs.Length} given");
            else
                for (int i = 0; i < a.PositionalArgs.Length; i++)
                    if (AttributeArgumentType(a.PositionalArgs[i]) is { } type && !EmitTypeText.Same(type, a.Ctor.ParameterTypes[i]))
                        Report($"positional argument {i} of {attribute} is {EmitTypeText.Format(type)}, the parameter {EmitTypeText.Format(a.Ctor.ParameterTypes[i])}");
            // an argument is an elem or an SZARRAY of elems (ECMA-335 II.23.3; the repository's description arrays)
            foreach (var arg in a.PositionalArgs.Concat(a.NamedArgs.Select(n => n.Value)))
                switch (arg)
                {
                    case Constant c when !IsAttributeArgumentType(c.ConstantType):
                        Report($"an argument of {EmitTypeText.Format(c.ConstantType)} is no attribute argument type");
                        break;
                    case ArrayInit array when !IsAttributeArgumentType(array.Element):
                        Report($"an array argument of {EmitTypeText.Format(array.Element)} elements is no attribute argument type");
                        break;
                    case ArrayInit array when array.Elements.Any(e => e is not Constant):
                        Report("an element of an array argument is no constant");
                        break;
                    case ArrayInit array when array.Elements.OfType<Constant>().FirstOrDefault(c => !EmitTypeText.Same(c.ConstantType, array.Element)) is { } stray:
                        Report($"an element of an array argument of {EmitTypeText.Format(array.Element)} elements is {EmitTypeText.Format(stray.ConstantType)}");
                        break;
                    case Constant or ArrayInit:
                        break;
                    default:
                        Report($"an argument is a {arg.GetType().Name}, neither a constant nor a one-dimensional array of constants");
                        break;
                }
            foreach (var named in a.NamedArgs) Name(named, named.Name, findings, where);
        }
    }

    /// <summary>The type an attribute argument states: a constant's type, or the one-dimensional array of an array argument's elements; null for any other expression,
    /// which <see cref="Attributes"/> reports.</summary>
    private static EmitType? AttributeArgumentType(EmitExpr argument) => argument switch
    {
        Constant c => c.ConstantType,
        ArrayInit array => new ArrayType(array.Element),
        _ => null,
    };

    private static bool IsAttributeArgumentType(EmitType type) => type is RuntimeType || (type is PrimitiveType p && IsConstantPrimitive(p.Kind));

    /// <summary>The primitives a constant or an attribute argument may be of: bool, char, the integers up to 64 bits, float, double and string.</summary>
    private static bool IsConstantPrimitive(Primitive p) => p is Primitive.Boolean or Primitive.Char or Primitive.SByte or Primitive.Byte or Primitive.Int16
        or Primitive.UInt16 or Primitive.Int32 or Primitive.UInt32 or Primitive.Int64 or Primitive.UInt64 or Primitive.Single or Primitive.Double or Primitive.String;

    /// <summary>D3: the name is a C# identifier and no keyword.</summary>
    private static void Name(EmitNode node, string name, List<EmitTreeFinding> findings, string where)
    {
        if (!IsIdentifier(name)) findings.Add(new(node.Origin, null, where, $"D3: '{name}' is no C# identifier"));
    }

    /// <summary>Whether <paramref name="name"/> is a C# identifier and no keyword: D3's test, which B8 asks of a label's name.</summary>
    /// <remarks>The C# grammar's identifier (the C# specification, Lexical structure, Identifiers): a letter character (Unicode Lu, Ll, Lt, Lm, Lo or Nl) or <c>_</c>, then letter,
    /// decimal-digit (Nd), connecting (Pc), combining (Mn, Mc) or formatting (Cf) characters. A COBOL word of extended letters keeps its letters (a Roman numeral is Nl, a
    /// decomposed accent Mn), as the C# text has always spelled it.</remarks>
    internal static bool IsIdentifier(string name) =>
        name.Length > 0 && (IsLetterCharacter(name[0]) || name[0] == '_') && name.All(IsPartCharacter) && !Keywords.Contains(name);

    private static bool IsLetterCharacter(char c) => char.GetUnicodeCategory(c) is UnicodeCategory.UppercaseLetter or UnicodeCategory.LowercaseLetter
        or UnicodeCategory.TitlecaseLetter or UnicodeCategory.ModifierLetter or UnicodeCategory.OtherLetter or UnicodeCategory.LetterNumber;

    private static bool IsPartCharacter(char c) => IsLetterCharacter(c) || char.GetUnicodeCategory(c) is UnicodeCategory.DecimalDigitNumber
        or UnicodeCategory.ConnectorPunctuation or UnicodeCategory.NonSpacingMark or UnicodeCategory.SpacingCombiningMark or UnicodeCategory.Format;

    /// <summary>D17's most-specific-implementation rule (C# CS8705), apart from the runtime's metadata so it is testable: for each base
    /// member (<c>Base|Member(parameters)</c>) that two or more interfaces of the set give a default body, the pairs of givers neither of which inherits the other, unless
    /// <paramref name="ownImplementation"/> says the type implements the member itself (explicitly, or by a public instance member), which is then the most specific one.</summary>
    internal static IEnumerable<(string Member, string First, string Second)> AmbiguousDefaults(IReadOnlyDictionary<string, List<string>> givers, Func<string, string, bool> inherits,
        Func<string, bool> ownImplementation)
    {
        foreach (var (d, list) in givers.OrderBy(g => g.Key, StringComparer.Ordinal))
        {
            if (list.Count < 2 || ownImplementation(d)) continue;
            for (int i = 0; i < list.Count; i++)
                for (int j = i + 1; j < list.Count; j++)
                    if (!inherits(list[i], list[j]) && !inherits(list[j], list[i])) yield return (d, list[i], list[j]);
        }
    }

    internal static string? ShapeProblem(IReadOnlyDictionary<string, TypeDecl> types, EmitType t, bool top, bool isReturn) => t switch
    {
        PrimitiveType { Kind: Primitive.Void } => top && isReturn ? null : "holds void",
        ByRefType => "holds a by-ref",
        GenericParameter => "holds a generic parameter, which nothing in the module declares",
        ModuleType m when types.TryGetValue(m.QualifiedName, out var decl) && decl.Kind == TypeDeclKind.StaticClass => $"holds the static class {m.QualifiedName}",
        RuntimeType r when r.Type.Arity != 0 => "holds a generic runtime type named without its arguments",
        // an array's element may be annotated possibly null over a reference type (CobolVarGroup[]?[], a published record's object-reference table)
        ArrayType { Element: NullableType annotated } when !IsValueType(types, annotated.Inner) => ShapeProblem(types, annotated.Inner, false, false),
        ArrayType a => ShapeProblem(types, a.Element, false, false),
        NullableType => "holds a nullable annotation outside a type argument",
        GenericInstance { Definition: RuntimeType r } g when r.Type.Arity == g.Args.Length => g.Args.Select(x => ShapeProblem(types, x is NullableType annotated ? annotated.Inner : x, false, false)).FirstOrDefault(x => x is not null),
        GenericInstance => "holds a generic instance whose definition is no runtime type of its argument count",
        _ => null,
    };

    internal static bool IsValueType(IReadOnlyDictionary<string, TypeDecl> types, EmitType t) => t switch
    {
        PrimitiveType p => p.Kind is not (Primitive.String or Primitive.Object or Primitive.Void),
        ModuleType m => types.TryGetValue(m.QualifiedName, out var decl) && decl.Kind == TypeDeclKind.RecordStruct,
        RuntimeType r => RuntimeInterfaceMembers.IsValueType(r.Type),
        GenericInstance { Definition: RuntimeType r } => RuntimeInterfaceMembers.IsValueType(r.Type),   // Nullable<T>, ReadOnlySpan<T>
        _ => false,
    };

    /// <summary>D11 over a type argument: the first <see cref="NullableType"/> in <paramref name="t"/> that annotates a value type, or null. C# reads
    /// <c>long?</c> as <c>Nullable&lt;long&gt;</c>, another type, while an IL emitter drops the annotation as the metadata it is for a reference, so the two back ends would disagree;
    /// the tree states <c>Nullable&lt;T&gt;</c> as that generic instance, and an annotation only over a reference type.</summary>
    internal static NullableType? NullableValueArgument(IReadOnlyDictionary<string, TypeDecl> types, EmitType t) => t switch
    {
        NullableType n when IsValueType(types, n.Inner) => n,
        NullableType n => NullableValueArgument(types, n.Inner),
        ArrayType a => NullableValueArgument(types, a.Element),
        ByRefType r => NullableValueArgument(types, r.Element),
        GenericInstance g => g.Args.Select(x => NullableValueArgument(types, x)).FirstOrDefault(x => x is not null),
        _ => null,
    };

    /// <summary>The D11 finding of a value type annotated as a type argument, in <paramref name="within"/>.</summary>
    internal static string NullableValueArgumentMessage(NullableType annotated, string within) =>
        $"D11: the type argument {EmitTypeText.Format(annotated)} of {within} is a value type with a nullability annotation (C# reads it as Nullable<T>, an IL emitter as T)";

    /// <summary>Who may name a declaration: everyone (rank 2, public), the assembly (rank 1, internal), or the inside of the type <see cref="Scope"/> (rank 0, private).</summary>
    private readonly record struct Domain(int Rank, string? Scope)
    {
        /// <summary>Whether everything that may name <paramref name="inner"/> may name this.</summary>
        public bool Contains(Domain inner) => Rank > 0 ? inner.Rank <= Rank : inner.Rank == 0 && (inner.Scope == Scope || inner.Scope!.StartsWith(Scope + ".", StringComparison.Ordinal));

        /// <summary>The domain of what both may name: on one nesting chain, the narrower.</summary>
        public Domain Intersect(Domain other) => (Rank, other.Rank) switch
        {
            ( > 0, > 0) => Rank <= other.Rank ? this : other,
            (0, > 0) => this,
            ( > 0, 0) => other,
            _ => Scope!.Length >= other.Scope!.Length ? this : other,
        };

        public static Domain Of(Visibility visibility, string? scope) => visibility switch
        {
            Visibility.Private => new(0, scope),
            Visibility.Internal => new(1, null),
            _ => new(2, null),
        };
    }

    private sealed class TypeRules(DeclaredTypes types, List<EmitTreeFinding> findings, string qualified, TypeDecl type)
    {
        private void Report(EmitNode node, string where, string message) => findings.Add(new(node.Origin, null, where, message));

        private string At(string member) => qualified + "." + member;

        public void Run()
        {
            Name(type, type.Name, findings, qualified);
            Interfaces();
            Implementations();
            Contract();
            Hierarchy();
            Static();
            Members();
            Record();
            Layout();
            Attributes(type.Attributes, findings, qualified);
            foreach (var c in type.Constants) Constant(c);
            foreach (var f in type.Fields)
            {
                if (f.Initializer is not null && !f.IsStatic && type.Kind == TypeDeclKind.RecordStruct)
                    Report(f, At(f.Name), $"D18: the instance field '{f.Name}' of a record struct has an initializer (CS8983): the node set declares no constructor to run it, and default(T) runs none");
                Declared(f, At(f.Name), f.Type, f.Nullability, "field", isReturn: false, f.Visibility);
                Attributes(f.Attributes, findings, At(f.Name));
            }
            foreach (var m in type.Methods)
            {
                Declared(m, At(m.Name), m.Return, m.ReturnNullability, "return type", isReturn: true, m.Visibility);
                foreach (var p in m.Parameters) Accessible(p, At(m.Name), p.Type, $"parameter '{p.Name}'", m.Visibility);
                Parameters(types, m.Parameters, findings, At(m.Name));
                Attributes(m.Attributes, findings, At(m.Name));
                Attributes(m.ReturnAttributes, findings, At(m.Name) + "(return)");
            }
            // a get-only property may return by reference (C# ref T P { get; }; ECMA-335 II.23.2.5, a PropertySig of BYREF Type): its type is then the
            // variable's, checked as a field's would be, and what its getter returns is B12's
            foreach (var p in type.Properties)
                Declared(p, At(p.Name), p.Type is ByRefType { Kind: EmitRefKind.Ref } byRef ? byRef.Element : p.Type, p.Nullability, "property", isReturn: false, p.Visibility);
            foreach (var p in type.AutoProperties) Declared(p, At(p.Name), p.Type, p.Nullability, "property", isReturn: false, p.Visibility);
            ReadOnlyMembers();
            Constructors();
            TypeInitializers();
            Slots();
        }

        /// <summary>D23: the class hierarchy's slots. A virtual slot is an instance member of a class; a new one stands in an open class and is not private
        /// (CS0549, CS0621); an override names the virtual method it overrides (<see cref="MethodDecl.Overridden"/>), which a proper base class declares, not final (CS0239), of the
        /// override's name, parameters and access (CS0507), and returns that method's type or a class derived from it (C# 9 covariant returns, ECMA-335 II.10.3.4); a hiding member
        /// is no slot. Protected access belongs to a class's members (CS0666). A constructor of a class with a base calls one of the base's constructors (II.10.5.1), and a class
        /// with a base and no constructor derives from one with an accessible parameterless one, which the constructor C# gives it calls (CS1729).</summary>
        private void Slots()
        {
            bool isClass = type.Kind is TypeDeclKind.Class or TypeDeclKind.SealedClass;
            foreach (var member in type.Members)
                if (Access(member) == Visibility.Protected && !isClass) Report(member, qualified, $"D23: a member of the {type.Kind} {type.Name} is protected (CS0666)");
            foreach (var m in type.Methods.Where(m => m.Slot != MethodSlot.Abstract))
                Slot(m, At(m.Name), m.Slot, m.Overridden, m.Name, [.. m.Parameters.Select(p => p.SignatureType)], m.Return, m.IsStatic, m.Visibility,
                    explicitly: m.ExplicitInterface is not null, m.IsReadOnly, m.HidesInherited);
            foreach (var p in type.Properties)
                Slot(p, At(p.Name), p.Slot, p.Overridden, p.GetterName, [], p.Type, p.IsStatic, p.Visibility, explicitly: p.ExplicitInterface is not null, readOnly: false, p.HidesInherited);
            if (!isClass) return;
            foreach (var c in type.Constructors)
            {
                string where = At(ConstructorDecl.MetadataName);
                if (type.BaseType is null && c.Base is not null) Report(c, where, "D23: a constructor of a class with no base type states a base call");
                else if (type.BaseType is { } baseType && c.Base is not { } call) Report(c, where, $"D23: a constructor of a class derived from {EmitTypeText.Format(baseType)} states no base call");
                else if (type.BaseType is { } stated && c.Base is { } named && !EmitTypeText.Same(named.Ctor.DeclaringType, stated))
                    Report(c, where, $"D23: the base call names a constructor of {EmitTypeText.Format(named.Ctor.DeclaringType)}, and the base type is {EmitTypeText.Format(stated)}");
            }
            if (type.BaseType is { } implicitBase && type.Constructors.IsEmpty && !HasParameterlessConstructor(types, implicitBase))
                Report(type, qualified, $"D23: the class declares no constructor, and its base {EmitTypeText.Format(implicitBase)} has no accessible parameterless one for the implicit constructor to call (CS1729)");
        }

        private static Visibility? Access(EmitMember member) => member switch
        {
            ConstDecl c => c.Visibility,
            FieldDecl f => f.Visibility,
            MethodDecl m => m.Visibility,
            PropertyDecl p => p.Visibility,
            AutoPropertyDecl a => a.Visibility,
            ConstructorDecl c => c.Visibility,
            TypeDecl t => t.Visibility,
            _ => null,
        };

        private void Slot(EmitMember member, string where, MethodSlot slot, MethodRef? overridden, string name, ImmutableArray<EmitType> parameters, EmitType returns, bool isStatic,
            Visibility visibility, bool explicitly, bool readOnly, bool hides)
        {
            if (slot == MethodSlot.Direct)
            {
                if (overridden is not null) Report(member, where, $"D23: '{name}' is no override and names an overridden method");
                if (hides && type.Kind is not (TypeDeclKind.Class or TypeDeclKind.SealedClass or TypeDeclKind.Interface)) Report(member, where, $"D23: '{name}' hides an inherited member in a {type.Kind}");
                return;
            }
            if (type.Kind is not (TypeDeclKind.Class or TypeDeclKind.SealedClass)) { Report(member, where, $"D23: the virtual slot '{name}' stands in a {type.Kind}"); return; }
            if (isStatic) Report(member, where, $"D23: the virtual slot '{name}' is static");
            if (explicitly) Report(member, where, $"D23: the virtual slot '{name}' is an explicit implementation");
            if (readOnly) Report(member, where, $"D23: the virtual slot '{name}' is readonly");
            if (hides) Report(member, where, $"D23: the virtual slot '{name}' hides an inherited member");
            if (visibility == Visibility.Private) Report(member, where, $"D23: the virtual slot '{name}' is private (CS0621)");
            if (slot == MethodSlot.Virtual)
            {
                if (type.Kind == TypeDeclKind.SealedClass) Report(member, where, $"D23: the new virtual slot '{name}' stands in a sealed class (CS0549)");
                if (overridden is not null) Report(member, where, $"D23: the new virtual slot '{name}' names an overridden method");
                return;
            }
            if (overridden is null) { Report(member, where, $"D23: the override '{name}' names no overridden method"); return; }
            if (overridden.Name != name || overridden.IsStatic || overridden.GenericArity != 0 || overridden.ParameterTypes.Length != parameters.Length
                || !overridden.ParameterTypes.Zip(parameters).All(x => EmitTypeText.Same(x.First, x.Second)))
                Report(member, where, $"D23: the override '{name}' names {overridden.Name}, of another name, staticness or parameters (CS0115)");
            // a class the module only names (EmitModule.OoTypes) answers none of these here: Roslyn reads it, and the IL emitter refuses a module that names one
            bool? isBase = IsProperBase(types, type, overridden.DeclaringType);
            if (isBase == false) { Report(member, where, $"D23: the override '{name}' names a method of {EmitTypeText.Format(overridden.DeclaringType)}, which is no base class of {qualified}"); return; }
            if (ConvertsByReference(types, returns, overridden.ReturnType) == false)
                Report(member, where, $"D23: the override '{name}' returns {EmitTypeText.Format(returns)}, which converts to {EmitTypeText.Format(overridden.ReturnType)} by no implicit reference conversion (CS0508)");
            var overridable = OverridableAccess(types, overridden);
            if (!overridable.Known) return;
            if (overridable.Access is not { } access) Report(member, where, $"D23: the override '{name}' names {EmitTypeText.Format(overridden.DeclaringType)}.{overridden.Name}, which is no virtual method that may be overridden (CS0506, CS0239)");
            else if (access != visibility) Report(member, where, $"D23: the override '{name}' is {visibility.ToString().ToLowerInvariant()}, and the method it overrides {access.ToString().ToLowerInvariant()} (CS0507)");
        }

        private void TypeInitializers()
        {
            var initializers = type.StaticConstructors;
            if (initializers.IsEmpty) return;
            string where = At(StaticConstructorDecl.MetadataName);
            if (type.Kind == TypeDeclKind.Interface) Report(initializers[0], where, "D24: an interface declares a type initializer, which the node set gives none");
            if (initializers.Length > 1) Report(initializers[1], where, $"D24: the type declares {initializers.Length} type initializers (CS0111)");
        }

        /// <summary>D19 and, over each constructor's parameters, D10 to D12 and D14. A record struct may declare one constructor, public and of no parameters
        /// (C# 10's explicit parameterless struct constructor, which must be public, CS8958); the node set gives a struct no other.</summary>
        private void Constructors()
        {
            var signatures = new HashSet<string>(StringComparer.Ordinal);
            foreach (var c in type.Constructors)
            {
                string where = At(ConstructorDecl.MetadataName);
                if (type.Kind == TypeDeclKind.StaticClass) Report(c, where, "D19: a constructor stands in a static class, which the node set gives none");
                else if (type.Kind == TypeDeclKind.RecordStruct && (!c.Parameters.IsEmpty || c.Visibility != Visibility.Public))
                    Report(c, where, $"D19: a record struct's constructor is {c.Visibility.ToString().ToLowerInvariant()} of {c.Parameters.Length} parameter(s): the node set gives a record struct only a public one of none");
                string signature = Signature(ConstructorDecl.MetadataName, c.Parameters.Select(p => p.SignatureType));
                if (!signatures.Add(signature)) Report(c, where, $"D19: two constructors of the type take ({string.Join(", ", c.Parameters.Select(p => EmitTypeText.Format(p.SignatureType)))})");
                foreach (var p in c.Parameters) Accessible(p, where, p.Type, $"parameter '{p.Name}'", c.Visibility);
                Parameters(types, c.Parameters, findings, where);
            }
        }

        /// <summary>D20, the declaration half: a readonly method is an instance method (CS8657) of a record struct (CS0106). What its body may write through
        /// <c>this</c> is <see cref="EmitBodyChecker"/>'s half.</summary>
        private void ReadOnlyMembers()
        {
            foreach (var m in type.Methods.Where(m => m.IsReadOnly))
            {
                if (m.IsStatic) Report(m, At(m.Name), $"D20: the static method '{m.Name}' is readonly");
                if (type.Kind != TypeDeclKind.RecordStruct) Report(m, At(m.Name), $"D20: the readonly method '{m.Name}' is a member of a type that is no record struct");
            }
        }

        /// <summary>D21: an interface states a contract and a class does not. The slot of every method agrees with its type: an abstract one is an
        /// interface's (public, instance, no explicit interface, and no body but one that throws, which answers where the class of the object has no such method), an interface's method is abstract, and only an interface's hides an inherited one; an interface holds no
        /// instance state (no instance field, property, auto-implemented property or constructor). An interface that the compiler makes for a class, which states what it conforms to, extends no other, because the
        /// loader and the C# compiler expand what each interface of a line lists for every class of the line; an INTERFACE-ID's extends those it inherits (§2023:9.3.10). A type may list a module interface, and <see cref="Hierarchy"/> holds it to implement the members.</summary>
        private void Contract()
        {
            bool isInterface = type.Kind == TypeDeclKind.Interface;
            foreach (var m in type.Methods)
            {
                bool abstractSlot = m.Slot == MethodSlot.Abstract;
                if (abstractSlot && !isInterface) Report(m, At(m.Name), $"D21: the abstract method '{m.Name}' stands in a type that is no interface");
                if (m.HidesInherited && !isInterface) Report(m, At(m.Name), $"D21: the method '{m.Name}' hides an inherited one in a type that is no interface");
                if (!isInterface) continue;
                if (!abstractSlot) Report(m, At(m.Name), $"D21: the interface's method '{m.Name}' is not abstract");
                if (m.IsStatic) Report(m, At(m.Name), $"D21: the interface's method '{m.Name}' is static");
                if (m.Visibility != Visibility.Public) Report(m, At(m.Name), $"D21: the interface's method '{m.Name}' is {m.Visibility.ToString().ToLowerInvariant()}");
                if (m.HasBody && m.Body.Statements is not [Throw]) Report(m, At(m.Name), $"D21: the abstract method '{m.Name}' has a body that does more than throw");
                if (m.ExplicitInterface is not null) Report(m, At(m.Name), $"D21: the interface's method '{m.Name}' implements another interface's member");
                if (m.IsReadOnly) Report(m, At(m.Name), $"D21: the interface's method '{m.Name}' is readonly");
            }
            if (isInterface)
            {
                foreach (var f in type.Fields.Where(f => !f.IsStatic)) Report(f, At(f.Name), $"D21: the interface declares the instance field '{f.Name}'");
                foreach (var p in type.Properties) Report(p, At(p.Name), $"D21: the interface declares the property '{p.Name}'");
                foreach (var p in type.AutoProperties) Report(p, At(p.Name), $"D21: the interface declares the property '{p.Name}'");
                foreach (var c in type.Constructors) Report(c, At(ConstructorDecl.MetadataName), "D21: the interface declares a constructor");
                if (type.Attributes.Any(static a => a.Ctor.DeclaringType is GenericInstance { Definition: var stated } && EmitTypeText.Same(stated, RuntimeRefs.Types.ConformsToAttribute_1)))
                    foreach (var extended in type.Interfaces) Report(type, qualified, $"D21: the class interface extends {EmitTypeText.Format(extended)}, and the class that has both lists them");
            }
            foreach (var listed in type.Interfaces)
                switch (listed)
                {
                    case ModuleType m when types.TryGetValue(m.QualifiedName, out var decl) && decl.Kind != TypeDeclKind.Interface:
                        Report(type, qualified, $"D21: the type lists {m.QualifiedName}, which is no interface");
                        break;
                    case not (RuntimeType or ModuleType):
                        Report(type, qualified, $"D21: the type lists {EmitTypeText.Format(listed)}, which is no interface type");
                        break;
                }
        }

        /// <summary>D22: the base type is a class that can be derived from (a runtime class, or an open module class that does not derive from this
        /// type), only a class states one, and a class that lists a module interface implements each abstract member of it and of the interfaces it inherits with a public instance
        /// method of its name and signature.</summary>
        private void Hierarchy()
        {
            if (type.BaseType is { } baseType)
            {
                string text = EmitTypeText.Format(baseType);
                if (type.Kind is not (TypeDeclKind.Class or TypeDeclKind.SealedClass)) Report(type, qualified, $"D22: the {type.Kind} {type.Name} states a base type");
                else if (baseType is ModuleType module)
                {
                    if (types.TryGetValue(module.QualifiedName, out var decl))
                    {
                        if (decl.Kind != TypeDeclKind.Class) Report(type, qualified, $"D22: the base type {text} is {(decl.Kind == TypeDeclKind.SealedClass ? "sealed" : "no class that can be derived from")} (CS0509)");
                        var seen = new HashSet<string>(StringComparer.Ordinal) { qualified };
                        for (ModuleType? up = module; up is not null; up = types.TryGetValue(up.QualifiedName, out var parent) ? parent.BaseType as ModuleType : null)
                            if (!seen.Add(up.QualifiedName))
                            {
                                Report(type, qualified, $"D22: the type derives from itself through {text} (CS0146)");
                                break;
                            }
                    }
                }
                else if (baseType is not RuntimeType) Report(type, qualified, $"D22: the base type {text} is no class");
            }
            if (type.Kind == TypeDeclKind.Interface) return;
            var interfaces = new Dictionary<string, TypeDecl>(StringComparer.Ordinal);
            void Add(ModuleType face)
            {
                if (!types.TryGetValue(face.QualifiedName, out var decl) || decl.Kind != TypeDeclKind.Interface || interfaces.ContainsKey(face.QualifiedName)) return;
                interfaces[face.QualifiedName] = decl;
                foreach (var inherited in decl.Interfaces.OfType<ModuleType>()) Add(inherited);
            }
            foreach (var listed in type.Interfaces.OfType<ModuleType>()) Add(listed);
            // a public instance member of a base class of the module implements an interface member too (C# interface mapping, ECMA-334 clause 18.6.5)
            var chain = new List<TypeDecl> { type };
            for (var up = type.BaseType; up is not null;)
            {
                if (up is not ModuleType baseModule) return;   // a runtime class's public members (BASE's New, FactoryObject) may implement the interface's: unseen
                if (!types.TryGetValue(baseModule.QualifiedName, out var baseDecl)) return;   // a class of another assembly: unseen
                chain.Add(baseDecl);
                up = baseDecl.BaseType;
                if (chain.Count > types.Count) return;   // a cycle: D22 reports it
            }
            foreach (var (name, face) in interfaces.OrderBy(i => i.Key, StringComparer.Ordinal))
                foreach (var member in face.Methods.Where(m => m.Slot == MethodSlot.Abstract))
                {
                    // a public instance method of its name and signature, or an explicit implementation of it (C#'s interface mapping takes the explicit one first)
                    bool implemented = chain.SelectMany(t => t.Methods).Any(m => (m.ExplicitInterface is null ? !m.IsStatic && m.Visibility == Visibility.Public
                            : m.ExplicitInterface is ModuleType e && e.QualifiedName == name)
                        && m.Name == member.Name
                        && m.Parameters.Length == member.Parameters.Length && m.Parameters.Zip(member.Parameters).All(p => EmitTypeText.Same(p.First.SignatureType, p.Second.SignatureType))
                        && EmitTypeText.Same(m.Return, member.Return));
                    if (!implemented) Report(type, qualified, $"D22: the type implements neither {name}.{member.Name} nor lists it explicitly (CS0535)");
                }
        }

        // The interface list.
        private void Interfaces()
        {
            var seen = new HashSet<string>(StringComparer.Ordinal);
            foreach (var i in type.Interfaces)
            {
                if (!seen.Add(EmitTypeText.Format(i))) Report(type, qualified, $"D4: the interface {EmitTypeText.Format(i)} is listed twice");
                if (i is RuntimeType { Type.Arity: not 0 }) Report(type, qualified, $"D4: the interface {EmitTypeText.Format(i)} is generic and named without its arguments");
            }
            if (type.Kind == TypeDeclKind.StaticClass && !type.Interfaces.IsDefaultOrEmpty) Report(type, qualified, "D4: a static class implements an interface");
        }

        /// <summary>D16 for an explicit implementation of a member of an interface the module declares (the OO covariant-return adapter): the type lists
        /// the interface or one that inherits it, the interface declares an abstract method of its name, parameters and return, and the implementation is a private instance
        /// method, implemented once. An interface of another assembly the module only names (EmitModule.OoTypes) is unseen here: Roslyn reads it, and the IL emitter refuses
        /// a module that names one.</summary>
        private void ModuleExplicit(MethodDecl m)
        {
            string where = At(m.Name);
            if (m.ExplicitInterface is not ModuleType face) { Report(m, where, $"D16: the explicit implementation of '{m.Name}' names {EmitTypeText.Format(m.ExplicitInterface!)}, which is no interface"); return; }
            if (m.IsStatic) Report(m, where, $"D16: the explicit implementation of {face.QualifiedName}.{m.Name} is static");
            if (m.Visibility != Visibility.Private) Report(m, where, $"D16: the explicit implementation of {face.QualifiedName}.{m.Name} has an access of its own");
            if (!types.TryGetValue(face.QualifiedName, out var decl)) return;
            if (decl.Kind != TypeDeclKind.Interface) { Report(m, where, $"D16: the explicit implementation of '{m.Name}' names {face.QualifiedName}, which is no interface"); return; }
            var listed = new HashSet<string>(StringComparer.Ordinal);
            void Add(ModuleType f)
            {
                if (!listed.Add(f.QualifiedName) || !types.TryGetValue(f.QualifiedName, out var d)) return;
                foreach (var inherited in d.Interfaces.OfType<ModuleType>()) Add(inherited);
            }
            foreach (var f in type.Interfaces.OfType<ModuleType>()) Add(f);
            if (!listed.Contains(face.QualifiedName)) Report(m, where, $"D16: the type implements {face.QualifiedName}.{m.Name} explicitly but neither lists {face.QualifiedName} nor lists an interface that inherits it");
            if (!decl.Methods.Any(a => a.Slot == MethodSlot.Abstract && a.Name == m.Name && EmitTypeText.Same(a.Return, m.Return) && a.Parameters.Length == m.Parameters.Length
                    && a.Parameters.Zip(m.Parameters).All(p => EmitTypeText.Same(p.First.SignatureType, p.Second.SignatureType))))
                Report(m, where, $"D16: {face.QualifiedName} declares no method {m.Name}({string.Join(", ", m.Parameters.Select(p => EmitTypeText.Format(p.SignatureType)))}) of {EmitTypeText.Format(m.Return)}");
            if (type.Methods.Count(o => o.ExplicitInterface is ModuleType e && e.QualifiedName == face.QualifiedName && o.Name == m.Name
                    && o.Parameters.Select(p => EmitTypeText.Format(p.SignatureType, TypeTextParts.Dump)).SequenceEqual(m.Parameters.Select(p => EmitTypeText.Format(p.SignatureType, TypeTextParts.Dump)))) > 1)
                Report(m, where, $"D16: {face.QualifiedName}.{m.Name} is implemented explicitly twice");
        }

        /// <summary>D16 and D17: the explicit implementations name the interfaces and members the runtime declares, and every abstract member of every
        /// interface the type lists (and of the interfaces those inherit) is implemented, so the printed C# never meets CS0535 and the IL emitter never emits a class
        /// the loader refuses (a TypeLoadException for an unimplemented virtual).</summary>
        private void Implementations()
        {
            // the interfaces this type implements: the listed ones and everything they inherit
            if (type.Kind == TypeDeclKind.Interface) return;   // an interface states a contract, and implements none of it
            var closure = new Dictionary<string, ImmutableArray<InterfaceMember>>(StringComparer.Ordinal);
            // those a listed interface of the module inherits (an INTERFACE-ID that INHERITS FROM BaseInterface, §2023:16.2): the type may implement their members explicitly.
            // D17 does not ask for them: a carried class's interface inherits one that the class's runtime base class implements.
            var throughModule = new Dictionary<string, ImmutableArray<InterfaceMember>>(StringComparer.Ordinal);
            var walked = new HashSet<string>(StringComparer.Ordinal);
            void Walk(ModuleType face)
            {
                if (!walked.Add(face.QualifiedName) || !types.TryGetValue(face.QualifiedName, out var d)) return;
                foreach (var inherited in d.Interfaces)
                    if (inherited is ModuleType m) Walk(m);
                    else if (inherited is RuntimeType r && RuntimeInterfaceMembers.Declared(r.Type) is { } own)
                    {
                        throughModule[RuntimeInterfaceMembers.Key(r.Type)] = own;
                        foreach (string key in RuntimeInterfaceMembers.Bases(r.Type) ?? [])
                            if (RuntimeInterfaceMembers.DeclaredByKey(key) is { } above) throughModule[key] = above;
                    }
            }
            foreach (var face in type.Interfaces.OfType<ModuleType>()) Walk(face);
            foreach (var listed in type.Interfaces.OfType<RuntimeType>())
            {
                if (RuntimeInterfaceMembers.Bases(listed.Type) is not { } bases || RuntimeInterfaceMembers.Declared(listed.Type) is not { } own)
                {
                    Report(type, qualified, $"D17: the interface {EmitTypeText.Format(listed)} is declared by no runtime assembly the checker reads");
                    continue;
                }
                closure[RuntimeInterfaceMembers.Key(listed.Type)] = own;
                foreach (string key in bases)
                    if (RuntimeInterfaceMembers.DeclaredByKey(key) is { } inherited) closure[key] = inherited;
            }

            static string Parameters(IEnumerable<EmitType> types) => string.Join(", ", types.Select(t => EmitTypeText.Format(t, TypeTextParts.Shape)));
            var explicits = new HashSet<string>(StringComparer.Ordinal);
            void Explicit(EmitNode node, RuntimeType via, string name, bool isProperty, ImmutableArray<EmitType> parameters, EmitType result, bool isStatic, Visibility visibility)
            {
                string key = RuntimeInterfaceMembers.Key(via.Type), where = At(via.Type.Name + "." + name);
                if (isStatic) Report(node, where, $"D16: the explicit implementation of {key}.{name} is static");
                if (visibility != Visibility.Private) Report(node, where, $"D16: the explicit implementation of {key}.{name} has an access of its own");
                if (!closure.TryGetValue(key, out var members) && !throughModule.TryGetValue(key, out members))
                {
                    Report(node, where, $"D16: the type implements {key}.{name} explicitly but neither lists {key} nor lists an interface that inherits it");
                    return;
                }
                string shape = $"{key}.{name}({Parameters(parameters)}){(isProperty ? " property" : "")}";
                if (!explicits.Add(shape)) Report(node, where, $"D16: {shape} is implemented explicitly twice");
                if (!members.Any(m => m.Name == name && m.IsProperty == isProperty && m.Parameters.SequenceEqual(parameters.Select(t => EmitTypeText.Format(t, TypeTextParts.Shape))) && m.Type == EmitTypeText.Format(result, TypeTextParts.Shape)))
                    Report(node, where, $"D16: {key} declares no {(isProperty ? "property" : "method")} {name}({Parameters(parameters)}) of {EmitTypeText.Format(result, TypeTextParts.Shape)}");
            }
            foreach (var m in type.Methods.Where(m => m.ExplicitInterface is RuntimeType))
                Explicit(m, (RuntimeType)m.ExplicitInterface!, m.Name, false, [.. m.Parameters.Select(p => p.SignatureType)], m.Return, m.IsStatic, m.Visibility);
            foreach (var m in type.Methods.Where(m => m.ExplicitInterface is not (null or RuntimeType)))
                ModuleExplicit(m);
            foreach (var p in type.Properties.Where(p => p.ExplicitInterface is not null))
                Explicit(p, p.ExplicitInterface!, p.Name, true, [], p.Type, p.IsStatic, p.Visibility);

            // what implements an interface member in the type itself: an explicit implementation of it, or a public instance member of its name and signature (a non-public
            // one implements nothing, CS0737); a class's own implementation is the most specific one, before any default body an interface gives
            bool Fits(MethodDecl m, InterfaceMember member) => m.Name == member.Name && m.Parameters.Select(x => EmitTypeText.Format(x.SignatureType, TypeTextParts.Shape)).SequenceEqual(member.Parameters) && EmitTypeText.Format(m.Return, TypeTextParts.Shape) == member.Type;
            bool FitsProperty(PropertyDecl p, InterfaceMember member) => p.Name == member.Name && EmitTypeText.Format(p.Type, TypeTextParts.Shape) == member.Type;
            bool Explicitly(string key, InterfaceMember member) => member.IsProperty
                ? type.Properties.Any(p => p.ExplicitInterface is { } e && RuntimeInterfaceMembers.Key(e.Type) == key && FitsProperty(p, member))
                : type.Methods.Any(m => m.ExplicitInterface is RuntimeType e && RuntimeInterfaceMembers.Key(e.Type) == key && Fits(m, member));
            MethodDecl? ImplicitMethod(InterfaceMember member) => member.IsProperty ? null : type.Methods.FirstOrDefault(m => m.ExplicitInterface is null && !m.IsStatic && Fits(m, member));
            PropertyDecl? ImplicitProperty(InterfaceMember member) => member.IsProperty ? type.Properties.FirstOrDefault(p => p.ExplicitInterface is null && !p.IsStatic && FitsProperty(p, member)) : null;
            bool ImplementsItself(string key, InterfaceMember member) =>
                Explicitly(key, member) || (ImplicitMethod(member)?.Visibility ?? ImplicitProperty(member)?.Visibility) == Visibility.Public;

            // an interface member a derived interface of the set gives a body (C#: `interface IProg : ISel { int ISel.D(string s) => -1; }`) is implemented by default
            // by signature (an overload's default releases that overload alone); two interfaces of the set that each give one and neither inherits the other make the
            // member ambiguous (CS8705; an AmbiguousImplementationException at run time), unless the type implements the member itself
            var byDefault = new Dictionary<string, List<string>>(StringComparer.Ordinal);
            foreach (string k in closure.Keys.OrderBy(k => k, StringComparer.Ordinal))
                foreach (string d in RuntimeInterfaceMembers.DefaultBodiesOf(k))
                {
                    if (!byDefault.TryGetValue(d, out var givers)) byDefault[d] = givers = [];
                    givers.Add(k);
                }
            bool OwnImplementation(string d)
            {
                int bar = d.IndexOf('|');
                string baseKey = d[..bar], signature = d[(bar + 1)..];
                return closure.TryGetValue(baseKey, out var declared)
                    && declared.Any(m => RuntimeInterfaceMembers.SignatureKey(m.Name, m.IsProperty ? [] : m.Parameters) == signature && ImplementsItself(baseKey, m));
            }
            foreach (var (d, first, second) in AmbiguousDefaults(byDefault, (derived, baseKey) => RuntimeInterfaceMembers.BasesByKey(derived).Contains(baseKey), OwnImplementation))
                Report(type, qualified, $"D17: {first} and {second} each give a default body for {d.Replace("|", ".")}, and neither inherits the other, and the type does not implement it itself, so no implementation is most specific (CS8705)");
            foreach (var (key, members) in closure.OrderBy(c => c.Key, StringComparer.Ordinal))
                foreach (var member in members.Where(m => m.IsAbstract))
                {
                    string name = $"{key}.{member.Name}";
                    if (member.IsStaticAbstract) { Report(type, qualified, $"D17: {name} is static abstract, which the checker does not model: a type that lists its interface is refused rather than passed"); continue; }
                    if (byDefault.ContainsKey(key + "|" + RuntimeInterfaceMembers.SignatureKey(member.Name, member.IsProperty ? [] : member.Parameters))) continue;
                    if (member.IsProperty && member.HasSetter) { Report(type, qualified, $"D17: {name} has a setter, which a get-only property cannot implement"); continue; }
                    if (Explicitly(key, member)) continue;
                    var implicitMethod = ImplicitMethod(member);
                    var implicitProperty = ImplicitProperty(member);
                    var visibility = implicitMethod?.Visibility ?? implicitProperty?.Visibility;
                    if (visibility is null) Report(type, qualified, $"D17: the type implements neither {name}({string.Join(", ", member.Parameters)}) nor lists it explicitly (CS0535)");
                    else if (visibility != Visibility.Public) Report((EmitNode?)implicitMethod ?? implicitProperty!, At(member.Name), $"D17: {name} is implemented by a member that is not public (CS0737)");
                }
        }

        // What a static class holds.
        private void Static()
        {
            if (type.Kind != TypeDeclKind.StaticClass) return;
            foreach (var f in type.Fields.Where(f => !f.IsStatic)) Report(f, At(f.Name), $"D5: instance field '{f.Name}' in a static class");
            foreach (var m in type.Methods.Where(m => !m.IsStatic)) Report(m, At(m.Name), $"D5: instance method '{m.Name}' in a static class");
            foreach (var p in type.Properties.Where(p => !p.IsStatic)) Report(p, At(p.Name), $"D5: instance property '{p.Name}' in a static class");
            foreach (var p in type.AutoProperties.Where(p => !p.IsStatic)) Report(p, At(p.Name), $"D5: instance property '{p.Name}' in a static class");
        }

        // D3, D6, D7: names and signatures.
        private void Members()
        {
            var names = new Dictionary<string, string>(StringComparer.Ordinal);       // name -> kind of its first non-method member
            void Member(EmitNode node, string name, string kind)
            {
                if (node is not TypeDecl) Name(node, name, findings, At(name));         // a nested type's name is its own Run's
                if (name == type.Name) Report(node, At(name), $"D6: {kind} '{name}' has its type's own name");
                if (!names.TryAdd(name, kind)) Report(node, At(name), $"D6: {kind} '{name}' shares its name with a {names[name]} of the type");
            }
            foreach (var c in type.Constants) Member(c, c.Name, "constant");
            foreach (var f in type.Fields) Member(f, f.Name, "field");
            foreach (var p in type.Properties)
                if (p.ExplicitInterface is null) Member(p, p.Name, "property");
                else Name(p, p.Name, findings, At(p.Name));     // an explicit implementation lives in its interface's name space (D16 holds it to the interface)
            foreach (var p in type.AutoProperties) Member(p, p.Name, "property");
            foreach (var n in type.Nested) Member(n, n.Name, "nested type");
            var getters = type.Properties.Where(p => p.ExplicitInterface is null).Select(p => p.GetterName)
                .Concat(type.AutoProperties.SelectMany(p => new[] { p.GetterName, p.SetterName })).ToHashSet(StringComparer.Ordinal);
            var signatures = new HashSet<string>(StringComparer.Ordinal);
            foreach (var m in type.Methods)
            {
                Name(m, m.Name, findings, At(m.Name));
                if (m.ExplicitInterface is not null) continue;                              // The interface's name space, not the type's
                if (m.Name == type.Name) Report(m, At(m.Name), $"D6: method '{m.Name}' has its type's own name");
                if (names.TryGetValue(m.Name, out var kind)) Report(m, At(m.Name), $"D6: method '{m.Name}' shares its name with a {kind} of the type");
                if (getters.Contains(m.Name)) Report(m, At(m.Name), $"D6: method '{m.Name}' has the name of a property's accessor");
                // C# overloads by ref-ness but never by ref against out (CS0663): the overload identity reads an out parameter as ref
                string signature = Signature(m.Name, m.Parameters.Select(p => p.RefKind == EmitRefKind.Out ? new ByRefType(p.Type, EmitRefKind.Ref) : p.SignatureType));
                if (!signatures.Add(signature)) Report(m, At(m.Name), $"D7: two methods of the type have the signature {signature}");
            }
        }

        // A record struct's synthesized members.
        private void Record()
        {
            if (type.Kind != TypeDeclKind.RecordStruct) return;
            var declared = type.Constants.Select(c => ((EmitNode)c, c.Name)).Concat(type.Fields.Select(f => ((EmitNode)f, f.Name)))
                .Concat(type.Methods.Select(m => ((EmitNode)m, m.Name))).Concat(type.Properties.Select(p => ((EmitNode)p, p.Name)))
                .Concat(type.AutoProperties.Select(p => ((EmitNode)p, p.Name))).Concat(type.Nested.Select(n => ((EmitNode)n, n.Name)));
            foreach (var (node, name) in declared)
                if (RecordSynthesized.Contains(name)) Report(node, At(name), $"D8: a record struct declares '{name}', a member its compiler synthesizes");
        }

        /// <summary>D9: a record struct holds no instance field whose type contains it again: a module record struct, or a generic instance with it among its
        /// arguments (a runtime generic's layout is the catalogue's, so every one is taken to hold its arguments, as <c>Nullable&lt;T&gt;</c> does).</summary>
        private void Layout()
        {
            if (type.Kind != TypeDeclKind.RecordStruct) return;
            var visiting = new HashSet<string>(StringComparer.Ordinal);
            bool Holds(EmitType t) => t switch
            {
                ModuleType m => types.KeyOf(m.QualifiedName) == qualified || (types.TryGetValue(m.QualifiedName, out var inner) && inner.Kind == TypeDeclKind.RecordStruct && Contains(inner, m.QualifiedName)),
                GenericInstance g => g.Args.Any(Holds),
                _ => false,
            };
            // an instance auto-implemented property is an instance field of the layout: its backing field
            bool Contains(TypeDecl s, string name) => visiting.Add(name)
                && s.Fields.Where(f => !f.IsStatic).Select(f => f.Type).Concat(s.AutoProperties.Where(p => !p.IsStatic).Select(p => p.Type)).Any(Holds);
            if (Contains(type, qualified)) Report(type, qualified, "D9: the record struct contains itself through its instance fields (an infinite layout)");
        }

        // A constant.
        private void Constant(ConstDecl c)
        {
            if (c.Value.ConstantType is not PrimitiveType p || !IsConstantPrimitive(p.Kind) || c.Value.Value is null)
                Report(c, At(c.Name), $"D13: constant '{c.Name}' of {EmitTypeText.Format(c.Value.ConstantType)} is no non-null bool, char, integer up to 64 bits, float, double or string");
        }

        /// <summary>D10, D11, D14 on one declared type: its shape, its nullability annotation, and its accessibility against the member's.</summary>
        private void Declared(EmitNode node, string where, EmitType declared, Nullability nullability, string what, bool isReturn, Visibility memberVisibility)
        {
            if (ShapeProblem(types, declared, top: true, isReturn) is { } problem) Report(node, where, $"D10: the {what} {EmitTypeText.Format(declared)} {problem}");
            if (nullability != Nullability.Oblivious && IsValueType(types, declared)) Report(node, where, $"D11: the {what} {EmitTypeText.Format(declared)} is a value type with a nullability annotation");
            if (NullableValueArgument(types, declared) is { } annotated) Report(node, where, NullableValueArgumentMessage(annotated, $"the {what} {EmitTypeText.Format(declared)}"));
            Accessible(node, where, declared, what, memberVisibility);
        }

        /// <summary>D14: every module type <paramref name="declared"/> names is at least as accessible as the member.</summary>
        private void Accessible(EmitNode node, string where, EmitType declared, string what, Visibility memberVisibility)
        {
            var member = Domain.Of(memberVisibility, qualified).Intersect(TypeDomain(qualified));
            foreach (string named in ModuleTypesIn(declared))
                if (types.ContainsKey(named) && !TypeDomain(types.KeyOf(named)).Contains(member))
                    Report(node, where, $"D14: the {what} names {named}, which is less accessible than the member");
        }

        private static IEnumerable<string> ModuleTypesIn(EmitType t) => t switch
        {
            ModuleType m => [m.QualifiedName],
            ArrayType a => ModuleTypesIn(a.Element),
            ByRefType b => ModuleTypesIn(b.Element),
            NullableType n => ModuleTypesIn(n.Inner),
            GenericInstance g => ModuleTypesIn(g.Definition).Concat(g.Args.SelectMany(ModuleTypesIn)),
            _ => [],
        };

        /// <summary>Who may name the module type <paramref name="name"/>: its own visibility within its container, narrowed by the container's.</summary>
        private Domain TypeDomain(string name)
        {
            int dot = name.LastIndexOf('.');
            string? container = dot < 0 ? null : name[..dot];
            var own = Domain.Of(types[name].Visibility, container);
            if (container is null) return own.Rank == 0 ? new(1, null) : own;      // a private top-level type is D2
            return own.Intersect(TypeDomain(container));
        }
    }
}
