# DESIGN: the intrinsic functions

Scope: how the compiler knows what an intrinsic function is, from the edition tables through binding, the bound tree
and lowering to the runtime bodies. This document states the structure to build, the measurements it rests on, and the
steps that reach it. Steps 1 to 3 of §7 are built: the carrier law and the numeric profile (§5.4), the identity (§5.1)
and the recipe table (§5.6). Nothing else in it is.

## 1. Recommendation

Do not put everything about a function into one declarative description. Put into data what is data, and make the
rest code that the C# compiler checks for completeness:

1. **One definition row per function, in `WiseOwl.Cobol.Editions`**, for what the standard states: the name, the
   editions, the general format (positions, classes, predicates, keywords), the type rule, the length of the returned
   value, the value domain, what fixes the value, and the rule numbers of each edition. Four tables become one.
2. **One numeric profile row per numeric function, in `compiler.bound`**, for what the implementor determines: the
   carriers the function has a body on and the shape of its value. It took the place of thirteen name sets and one dictionary (built, §5.4).
3. **One carrier law**: the decision "which carrier does this call's value arrive on" is written once, as a pure
   function in `compiler.bound`. The bind-time prediction and the renderer both call it (built, §5.4).
4. **A function identity that is an `enum`**, and per-function code written as total `switch` expressions over it, so
   that a new function fails the build in every layer until each has said what it does with it.
5. **Binding procedures, emission recipes and runtime bodies stay code.** The irregular formats (12 functions) keep a
   binder each, selected by a closed format type; 69 functions keep emission code of their own.

Step 1 of §7, the carrier law, stands alone. §7 also says where to stop.

The strongest argument against the whole design is in §4.4: about half of the recent intrinsic defects are errors
inside one body or one rule, which no arrangement of tables prevents.

## 2. What exists, measured

The tree measured is `79ce4ca50c`, before steps 1 to 3. The counting scripts match string literals that equal one of the 94 function
names, so the counts are lower bounds: a test such as `Name.StartsWith("EXCEPTION-")` is not counted.

### 2.1 Size

| Part | Files | Lines |
|---|---|---|
| Edition names (`Editions/IntrinsicFunctionNames.cs`) | 1 | 67 |
| Binding tables and rules (`IntrinsicCatalog`, `IntrinsicArgumentRules` and its `TypeSix` part, `IntrinsicResultType`, `IntrinsicCitations`, `IntrinsicCitationConcordance`, `IntrinsicAvailability`, `Model/IntrinsicCarrierFacts`) | 8 | 4,380 |
| Binder (`Procedure/Verbs/IntrinsicBinder.cs`) | 1 | 3,652 |
| Bound layer (`IntrinsicCarrierRules`, `FunctionValueLane`, `NumericLaneOf`, whose call arm is the intrinsic part) | 3 | 1,079 |
| Lowering (`IntrinsicRenderer` and its `Nodes` part, `IntrinsicCarrierBodies`, `IntrinsicBodies`, `IntrinsicNodes`, `FunctionDeviceText`) | 6 | 3,628 |
| Runtime (`Runtime/Intrinsics/`) | 20 | 6,705 |
| Drift tests (17 classes) | 17 | 2,800 |

### 2.2 Where a function's name decided something

Step 2 removed every site this section counts; the counts are the measure of what it replaced. Outside the runtime, ten files
branched on a function's name or keyed a table by it:

| Kind of site | Count |
|---|---|
| `case "NAME":` labels | 34 |
| switch-expression arms on a name | 67 |
| predicates (`Name is "X" or "Y"`, `Name == "X"`) | 60 |
| dictionary keys, in 5 dictionaries | 171 |
| name sets (`FrozenSet<string>`) | 10, with 101 members |

By file: `IntrinsicRenderer` 119 sites (31 labels, 35 arms, 19 predicates, the 34 keys of `Binary64Bodies`);
`IntrinsicCarrierRules` 127 (10 sets, the 16 keys of `WideWorkRules`, 10 arms and predicates); `IntrinsicArgumentRules`
94 keys; `IntrinsicBinder` 59 (25 arms, 32 predicates, 2 labels) in 18 members; `IntrinsicCarrierBodies` 27 keys; and
one to three each in `BoundExpr.cs` (`CurrentLocaleCategory`), `Flag85Rules`, `BooleanExpressionBinder`,
`OperandOrder`, `NumericRenderer` and `FunctionDeviceText`. Besides these, `IntrinsicCatalog` has 94 rows,
`IntrinsicFunctionNames` 94 names, `IntrinsicCitationConcordance` 113 rows that name a function, and
`IntrinsicCitations` two tables of rule renumberings covering 14 and 6 functions.

With the runtime's messages the name literals number 1,027 in 46 files.

### 2.3 Every kind of per-function fact, and where it is stated

| Fact | Stated in | Form |
|---|---|---|
| The name is a function of an edition | `IntrinsicFunctionNames` (four lists) | data |
| Type, arity, fold or runtime, domain, device form, length, value source | `IntrinsicCatalog` (`IntrinsicSig`) | data |
| Argument classes, predicates, cross rule | `IntrinsicCatalog` (`IntrinsicSig.Arguments`: an `ArgSchema`, or `Unscreened` with its reason) | data |
| Type rule of an argument-dependent function | `IntrinsicSig.Result`, `IntrinsicResultType.Resolve`, and `BindConvert` for CONVERT | data and code |
| Keyword phrases, name arguments, folds | 12 bespoke binders in `IntrinsicBinder`, entered by name tests in `BindFunctionResult` | code |
| What a phrase or a rule left on the call | 24 init-only properties of `BoundIntrinsicCall` (`TrimMode`, `FindLast`, `SubstituteModes`, `LengthInBytes`, …) | fields any call can carry |
| Edition differences inside a function | `ConstructRegistry` rows, `DialectBehaviors`, `ArgPredicate.Since`, `IntrinsicSig.ArgumentsIntroducedBy`, and direct comparisons of the dialect level in the binder | five mechanisms |
| The rule number at each edition | a 2023 citation in a string, translated by a regular expression through `IntrinsicCitationConcordance` and the two renumbering tables | data and text |
| Which carriers a function has, and its value's shape | `NumericProfile` (§5.4) | data, one row |
| Which carrier a call takes | `FunctionCarrierLaw.Decide` (§5.4) | code, once |
| The body on each carrier, and the body of a function of characters | `FunctionRecipe` (§5.6) | one table |
| The runtime member | `IntrinsicBody`, `DateBody`, `LocaleBody`, `EcBody` (224 `nameof` constants) | checked by the build |
| The DISPLAY form of the value | `IntrinsicSig.DeviceForm`, and `FunctionDeviceText` (MEAN by name) | data and code |

### 2.4 Facts stated in more than one place, and what forces agreement

| Fact | Places | What forces agreement |
|---|---|---|
| The set of functions | `IntrinsicFunctionNames`, `IntrinsicCatalog`, each a total row function over `IntrinsicFunction`; the concordance | the build (CS8509) |
| A function used as a key | every table, label and predicate over `IntrinsicFunction` | the build: a misspelt member does not compile |
| The carrier of a call | `FunctionCarrierLaw`, asked with what the binder knows of the arguments and with what the renderer knows | `FunctionCarrierLawTests` (the rendered carrier lies in the predicted ones); `NumericRenderer.AssertLane`, an internal error at compile time when it does not |
| The carriers a function has a body on | `NumericProfile.Columns`; the bodies of its `NumericRecipe` | `FunctionRecipe.Checked`, when the recipe table is built |
| "A binary64 argument makes the call a binary64" | `CarrierColumns.Binary64` | `IntrinsicFloatLaneArgumentRunDriftTests`: only a function whose every argument position is numeric declares the column |
| An argument position is an integer position | the schema; `IntrinsicCarrierFacts.IntegerPositions`; the choice of `IntArg`, `IntArgWide` or `IntArgWideSaturating` in each emission arm | nothing for the third |
| The type of a call | `BoundIntrinsicCall.ResultType` and `ResultCategory` | nothing |
| A phrase a function accepts | the bespoke binder; the message of a refused word | nothing |
| Which operand forms a position admits | the binder's screen; the renderer's intake for that position | nothing; the renderer has 8 run-time "loud" backstops for a form it has no arm for |
| The receiver's context | `ReceiverContext` (lowering) and `LaneContext` (bound) | `AssertLane` |

Of the 17 drift tests, 8 hold a table to the text of the standard and 9 hold one part of the compiler to another.
The first kind is the specification check and stays. The second kind exists because a fact has two homes.

## 3. Twelve defects, by structural cause

"Impossible" means the defect cannot be written. "Build" means the C# build or the compiler's type initialization
fails. "Test" means a test this design makes cheap to write would fail. "Not affected" means the design changes
nothing about it.

| Note | Structural cause | Under this design |
|---|---|---|
| PB7997: a refused phrase word was told the function takes no phrase, and the clause named was a placeholder | The phrases of a function exist only as code in its binder, so the shared message had no data to read | Impossible: the format row lists the keywords and the format's clause, and the message reads them |
| PB4125 (open): CONVERT's call has type Alphanumeric beside category National | Two type fields on one node, filled by two resolvers | Impossible: one resolved type; the category is derived from it |
| PB8142, the argument half: MOD, REM, MAX, MIN, ORD-MAX of an unsigned 16-byte item ended the run | For an argument the Int128 carrier cannot hold, the cascade fell through to the arm that narrows it | Test: the law's unit test gives every profile every argument carrier, the unsigned 16-byte one among them, and requires a column that holds it (§5.4) |
| FACTORIAL in the merge of this week: two branches changed its intake and its exact body | Its facts are in five files, so two correct changes did not meet in text | Build or merge: the row and the recipe are each one place |
| PB7986, second half: a numeric literal as CONVERT's argument-1 compiled and ended the run | The binder admitted an operand form the renderer's arm had no intake for | Test: the format row states the forms a position admits, so one sweep compiles every function with every admitted form on three back ends |
| PB7918: an integer argument past 64 bits was read as 0 | Each emission arm chooses its integer intake by hand | Test: the intake follows from the position's declared domain, and the same sweep sends a value past each width |
| PB7988: `CONCAT (SPACE N)` was alphanumeric | The type rule read argument-1 where the rule reads the list (§2023:15.18.3 AR2); the renderer decided separately how a figurative constant reads beside a national argument | The first half is not affected (a rule misread in one place). The second is impossible: the call carries the resolved class of its argument list and the renderer reads it |
| PB8140: INTEGER-OF-BOOLEAN of 128 positions and FACTORIAL past 33 ended the run | The Int128 body was the only one, although the value is not bounded by the argument's size | Not affected as a discovery. The fix is one profile row and one body where it was six files |
| PB7955: FACTORIAL under standard-decimal arithmetic multiplied upward | An error inside one runtime body | Not affected |
| PB7989: a pointer argument drew two messages | An error in the order of two screens in one type | Not affected |
| PB7996: `LENGTH (ALL "abc")` refused when FUNCTION is omitted | The list after a name was parsed as subscripts | Not affected (front end) |
| PB8006: MOVE of a function to a floating-point receiver stored another value than COMPUTE | The MOVE's sender context did not say its receiver is floating-point, nor did the context of a set of resultants with a floating-point one in it; the bound twin of the context says the same | Not affected. The two context types are outside this design (§8, risk 3) |
| PB8001 and PB8143: a value evaluated once lost digits | The value was held in an item with a PICTURE; two branches built two mechanisms for it | Not affected. `BoundHeldValue` is the one mechanism |

Totals over the 13 rows: impossible 2, build or merge 1, test 3, half-and-half 1, not affected 6.

## 4. Alternatives

### 4.1 Full unification: one description that also carries binding and emission

A row would hold the binding procedure and the emission recipe as data: an intake kind per argument, flags, the
body per carrier, and a small language for phrases. The renderer becomes an interpreter of rows.

It does not fit the functions. Twelve functions have formats a positional row cannot bind (§6.10). About 60 of the
94 have an emission arm with something of their own: the collating prefix of CHAR and ORD, the four flags of the
TEST-NUMVAL family, the store flag of MAX and MIN, the leap-second flag of the date parsers, the four paths of LENGTH.
A row language that covers them is a second programming language with one user, and an escape hatch used by two
thirds of the rows is the present design under another name. Rejected.

### 4.2 Leave the tables where they are; add a closed identity and total switches

Keep every table and every switch, re-key them from the name string to an `enum`, and make each switch total. This is
the cheapest change and it is part of the recommendation (§5.1, built). Alone it fixes the misspelt key and the forgotten
arm. It leaves:

- the carrier cascade written three times, because a total switch says nothing about three orderings of the same
  conditions;
- membership of a set, which no compiler checks (`FrozenSet<IntrinsicFunction>` is as silent as `FrozenSet<string>`);
- five ways to state an edition difference;
- the 9 drift tests that hold one part of the compiler to another.

### 4.3 The recommendation, restated against the two

Take all of §4.2, merge the tables that are data (§5.2, §5.3), write the cascade once (§5.4), and take from §4.1 only
the part that is declarative in the standard itself: the format row.

### 4.4 The case against doing more than the first step

Six of the thirteen defects of §3 are unaffected, and those six are the usual kind in this subsystem: the value of
one function on one carrier in one arithmetic mode. Their cost is in `NumericRenderer`, the runtime and the receiver
contexts. The existing drift tests already catch most disagreements between tables before a user does. Steps 4 to 7
of §7 move about 5,000 lines in the most defect-dense binder for a gain that is mainly in the cost of the next
function and the next edition, and the standard adds functions about once a decade. If the measure is wrong answers
fixed this quarter, steps 1 to 3 pay and the rest waits.

## 5. Target

### 5.1 Identity (built)

`WiseOwl.Cobol.Editions.Intrinsics` holds the identity and the table:

```csharp
/// <summary>The intrinsic functions of every edition, one member each.</summary>
public enum IntrinsicFunction { Abs, Acos, Annuity, /* … 94 members, in the order of their names … */ YearToYyyy }

/// <summary>A value of T for every function. The row function is a switch expression with an arm for every member and
/// no discard arm, so a member without an arm is CS8509 and fails the build.</summary>
public sealed class FunctionTable<T>
{
    public FunctionTable(Func<IntrinsicFunction, T> row);
    public static IReadOnlyList<IntrinsicFunction> Functions { get; }
    public T this[IntrinsicFunction function] { get; }
}
```

C# 15 has `closed` record hierarchies and no closed `enum`. A switch expression over an `enum` that names every member
and has no discard arm draws CS8524 (an unnamed value is not handled), which the build treats as an error, so each
table's row function disables CS8524 for itself and nothing else. CS8509 (a named member is missing) stays an error.
The table calls the row function for every member when it is built, so no unnamed value reaches it.

A written word becomes a function in one place, `IntrinsicFunctionNames.Named(word)`, and a function its word in
`IntrinsicFunctionNames.NameOf(function)`, which messages use. No other code compares a function's name with a literal.
The per-function code takes one of three forms:

- **A fact every function has or lacks is a total row function.** `IntrinsicFunctionNames.Row`, `IntrinsicCatalog.Build`,
  whose rows carry the argument rule (a schema, or the reason there is none, as the closed `ArgumentRule`),
  `DateTimeFormatArgument.RowOf`, `IntrinsicCallBinder.BindByItsOwnFormat` and `BoundIntrinsicCall.CurrentLocaleCategory`.
  A fact few functions have ends in one arm that names all the others and answers null, so a new function has to be put
  in one arm or the other.
- **A switch over functions another row already selected** (the message clause of the ALGEBRAIC and LOCALE functions, the
  emission arms of the renderer) names the functions it serves and throws for any other. The selecting row is the total one;
  a total switch here would repeat it.
- **A predicate** names members of the enum.

### 5.2 The definition: what the standard states

```csharp
namespace WiseOwl.Cobol.Editions.Intrinsics;

public sealed record FunctionDefinition(
    IntrinsicFunction Id,
    string Name,                    // the intrinsic-function-name
    EditionWindow Window,           // the edition that introduced it
    FunctionFormat Format,          // the general format and the argument rules
    ResultRule Result,              // the type: fixed, or from the arguments
    ResultLength Length,
    ValueSource ValueSource,
    ValueDomain? Domain = null);    // a rule on argument values that is screened at run time

/// <summary>The general format of a function. Closed: the binder switches on it.</summary>
public closed record FunctionFormat(RuleRef Clause);
public sealed record NoArguments(RuleRef Clause) : FunctionFormat(Clause);
public sealed record Positional(RuleRef Clause, ImmutableArray<Position> Positions, Position? Repeated = null,
    CrossRule Cross = default) : FunctionFormat(Clause);
/// <summary>A format with keywords. The row lists them; a binder of the function's own reads them.</summary>
public sealed record Phrased(RuleRef Clause, ImmutableArray<Position> Positions, Position? Repeated,
    ImmutableArray<PhraseWord> Words, CrossRule Cross = default) : FunctionFormat(Clause);

public sealed record Position(
    ArgClass Class,
    RuleRef Rule,
    Evaluation Evaluation = Evaluation.Value,
    ImmutableArray<ArgPredicate> Predicates = default,
    OperandForms Forms = OperandForms.Any,     // identifier, literal, expression: what the rule admits
    IntegerDomain? Integer = null,             // for an integer position: the range its rule states
    string? IntroducedBy = null);              // a ConstructRegistry row, when a later edition added the position

public enum Evaluation
{
    Value,        // the argument is evaluated and its value passed
    Description,  // the argument is not evaluated; its description is read (LENGTH, BYTE-LENGTH, the ALGEBRAIC functions)
    Name,         // a name resolved in the symbol table: a locale-name, an ordering-name, a file-name
}

public sealed record PhraseWord(string Word, string? IntroducedBy = null);

/// <summary>The type of the function. Closed: one resolver switches on it.</summary>
public closed record ResultRule;
public sealed record FixedType(IntrinsicType Type) : ResultRule;
public sealed record FollowsArgument1(bool IntegerOnly = false) : ResultRule;
public sealed record FollowsList(ListTypeRule Rule) : ResultRule;       // MAX, MIN, SUM, RANGE, CONCAT
public sealed record FollowsDestination : ResultRule;                   // CONVERT
```

`IntrinsicDefinitions.Of(IntrinsicFunction)` is one `FunctionTable<FunctionDefinition>`. `IntrinsicDefinitions.Named(word)`
and `NamesAt(edition)` are derived from it; the front end's COPY REPLACING screen asks the second. The definition has
no binding knowledge and names no type of the compiler, which is why it can stand in the lowest assembly.

`ArgClass`, `ArgPredicate`, `CrossArgRule`, `IntrinsicType`, `IntrinsicResultLength`, `IntrinsicValueSource` and
`IntrinsicDomain` move with it unchanged. The operand-class law (`ClassOf`, `CandidateClasses`, `SameClass`, the
type 6 classifier) serves every statement binder; it is `OperandClass`, `OperandUsage` and `TypeSixClassifier`, not part of
this design, and stays in binding.

### 5.3 Edition differences and citations

A function is the same row at every edition. What differs is an element of the row, and each such element names the
entry of the edition framework that governs it:

- a position or a phrase word a later edition added names its `ConstructRegistry` row (`IntroducedBy`), as
  `ArgumentsIntroducedBy` does for EXCEPTION-FILE; the binder refuses it through `ConstructRegistry.Check`;
- a predicate a later edition added keeps `ArgPredicate.Since`;
- a rule whose content differs names its `DialectBehavior` (`IntegerDomain.YearBelow10000` reads
  `DialectBehavior.IntegerDateFormBounded`).

`definition.At(edition)` returns the row with only the elements in force. The binder and the renderer read that and
compare no edition year. This extends `DESIGN-edition-framework.md` §2.5 and §2.8: the registry stays the one funnel;
the definition row is the one place that says which elements of a function pass through it.

A citation is data:

```csharp
/// <summary>A rule of a function's clause: the part, and its ordinal at each edition that prints it under another
/// number or not at all. The clause number is derived from the function's place in the edition's alphabetical order.</summary>
public readonly record struct RuleRef(IntrinsicFunction Function, ClausePart Part, int Ordinal,
    int? In1989 = null, int? In2002 = null, int? In2014 = null, bool AbsentBefore2023 = false);
public enum ClausePart { General, Format, Arguments, ReturnedValues }
```

`RuleRef.CiteAt(edition)` gives the citation of the edition in force. It replaces the 2023 citation strings, the
regular expression that reads them, `IntrinsicCitationConcordance` for function clauses, and the two renumbering
tables. The derivation of the clause number (`IntrinsicCatalog.Paragraph`) is kept. `IntrinsicEditionClausesDriftTests`
and `Intrinsic1989ModuleDriftTests`, which read the headings and rules of each edition's text, stay and read
`RuleRef`.

### 5.4 The numeric profile and the carrier law

**The law (built).** `Binding/Bound/FunctionCarrierLaw.cs` decides once which carrier a call's value is formed on:

```csharp
internal readonly record struct CarrierProfile(IntrinsicCarrierFacts Facts, bool ComparesStrings, bool MeanOfMiddlePair, bool CountIsRunTime)
{   NumericProfile Function { get; }    // the function's row
    CarrierColumns Columns { get; } }   // [Flags] Scaled, Wide, WholeAligned, ExactUnary, NativeSdidi, StandardSdidi,
                                        // StandardExpression, Binary64; the row's, less those that serve no string selection
internal readonly record struct ArgumentCarrier(NumericLane Lane, NumericLane Held, AlignedOperand? Stated, bool LiftRounds,
    bool Unsigned, FloatKind Kind);
internal readonly record struct ReceiverFacts(int? ScaleHeadroom);

internal closed record CarrierChoice;   // OnScaled, OnWide(WorkDigits), OnPastWide, OnWholeAligned, OnExactUnary,
                                        // OnSdidi(Standard), OnStandardExpression, OnBinary64(Kind)
internal static class FunctionCarrierLaw
{
    static CarrierChoice Decide(CarrierProfile function, IReadOnlyList<ArgumentCarrier> arguments, ArithmeticMode arithmetic,
        ReceiverFacts receiver, bool checksIntermediateRange);
    static CarrierChoice? DecidedByFunction(CarrierProfile function, ArithmeticMode arithmetic);
    static NumericLane ValueLane(CarrierProfile function, CarrierChoice choice);
    static NodeLane Widen(CarrierProfile function, IReadOnlyList<ArgumentCarrier> arguments,
        IReadOnlyList<IReadOnlySet<NumericLane>> argumentLanes, ArithmeticMode arithmetic, CarrierChoice choice,
        bool checksIntermediateRange);
}
```

Two callers ask it:

- `FunctionValueLane.Of`, the call arm of the bind-time lane walk, calls `Decide` with the arguments the bound tree describes and
  returns `Widen` of the answer.
- `IntrinsicRenderer.CarrierOf` calls `Decide` with the operands it rendered, and `RenderNum` switches on the answer. No body
  lookup returns null to mean "try the next arm".

An argument is read twice. `Lane` and `Kind` are what the bound tree proves of it; the binder and the renderer hold the same values, and they
alone decide whether the call is a binary64 and of which `FloatKind`. `Held` and `Stated` are the form and the digits of the value as far as the asker
knows them, which the renderer knows more precisely. So the two calls agree on binary64 and can differ only inside the exact
family, where the invariant is `ValueLane(Decide(precise)) ∈ Widen(Decide(coarse))`. `Widen` asks the law again with each
argument moved to the other exact forms its own lanes include, so it adds the SDIDI only where the function would form its value
there.

`OnWide` has two ways in: an argument that is wide, and a value that may pass the `Int128` carrier of arguments that are not
(`IntrinsicCarrierRules.ValueMayPassTheLane`: ABS of the least 16-byte binary value, a sum of values bounded only by their carrier).
The second is taken only where the statement does not check the range of its native intermediate (`checksIntermediateRange`,
DOC-A.1-179); where it does, the `Int128` body raises the size error condition. Both callers pass it from `LaneContext`. It moves the
choice inside the exact family alone, so a reader with no statement (the type 6 classifier) leaves it false.

An infinity is not a carrier: it is a value of the exact form and of the SDIDI (`CobolExact`, `CobolDec`), and
the law does not read it.

`FunctionCarrierLawTests` checks these properties over every numeric function of the catalog, every combination of 15 argument
states up to three arguments (the unsigned 16-byte item among them) and four receivers, without compiling a program:

- the invariant, and the agreement on binary64;
- `Decide` returns only a column the function declares, and each declared column is returned for some arguments;
- a function with an SDIDI body never takes `OnScaled` for an argument past the Int128 carrier, and the work of `OnWide` fits
  the wide form;
- a value that may pass its arguments' carrier is on an exact carrier that holds it, or on `OnScaled` where the range is checked, and
  the checked range changes no other choice;
- the recipe table is built, which refuses a recipe whose bodies are not its profile's columns;
- the argument states cover every `NumericLane`, so a new lane fails the test. A new `CarrierChoice` fails the build in the
  renderer, in `ValueLane` and in the test.

`NumericRenderer.AssertLane` stays as the check on real programs.

**The profile row (built).** `Binding/Bound/NumericProfile.cs` has one row per function, null for one that returns characters or bits:

```csharp
internal sealed record NumericProfile(
    ValueShape Shape,                 // Magnitude, Sign, Floor, Truncation, Fraction, Modulus, Remainder, Selection, Ordinal, Middle,
                                      // Midrange, Sum, Difference, Mean, Parse, Other
    CarrierColumns Columns,
    NativeFamily Family,              // Binary64 (the family of §2023:15.4.1) or Exact
    SdidiResult NativeSdidiResult,    // the native SDIDI body returns an SDIDI, a whole exact value, or a scale-0 integer
    ValueBound Bound,                 // ByArguments, ByFactorial, ByBooleanPositions
    StandardArgument StandardArgument); // Rounded, KeepsAllDigits, ByEdition: an argument under ARITHMETIC IS STANDARD
```

The shape is as fine as the questions asked of it. INTEGER and INTEGER-PART differ in the work digit a floor adds, MEDIAN and MIDRANGE in
that MEDIAN selects, and MOD and REM in the terms their alignment adds, so no coarser class (unary, pair, halved) answers for them. What
follows from the shape is a switch over every member: `ValueShapes.Selects`, `StandardValueIsTheSdidiBodys` and
`ConvertsTheArgument`; `IntrinsicCarrierRules.WideWork`, `ValueMayPassTheLane` and `AlignmentMayLeaveCarrier`; and the arms of
`RenderWide`, `RenderPastWide` and `RenderExactUnary`. An exact parse and a value a rule fixes are the shapes `Parse` and `Other`, not columns
of their own. `StandardArgument` is a column, because which functions have an equivalent arithmetic expression at 2002 and 2014 is read from the
text and follows from no shape.

### 5.5 Binding

```csharp
/// <summary>What a function's phrases and names left on the call. Closed, one leaf per format that has any.</summary>
public closed record FormatBinding;
public sealed record NoBinding : FormatBinding;
public sealed record TrimBinding(TrimEnd End) : FormatBinding;
public sealed record FindStringBinding(bool Last, bool Anycase) : FormatBinding;
public sealed record SubstituteBinding(ImmutableArray<SubstituteMode> Modes, bool Flat) : FormatBinding;
public sealed record LocaleBinding(LocaleRef Locale, Place? Held, bool Written) : FormatBinding;
public sealed record LengthBinding(bool Physical, bool OverCurrentImage) : FormatBinding;
// … ConvertBinding, ModuleNameBinding, NumvalCBinding, OrderingBinding, FileBinding, CollationBinding

public sealed record BoundIntrinsicCall(
    FunctionDefinition Definition, IReadOnlyList<BoundOperand> Args,
    IntrinsicType Type,               // the one resolved type; ResultCategory is CategoryOf(Type)
    PicCategory? ListClass,           // the class the argument list resolved to, where a rule makes it uniform
    FormatBinding Binding) : BoundExpr;
```

The 24 optional properties of today's node become leaves of `FormatBinding`, so a TRIM mode cannot be set on a call
of SUM and the TRIM recipe receives a `TrimBinding`.

The binder is one type per question (built; `DESIGN-architecture-review.md` §8.3 (5) lists them):

- `IntrinsicBinder`: what a function-identifier is (the keyword-omitted routing, the argument list of
  §2023:8.4.3.2.3, reference modification of the value, the window refusal, user functions and function pointers);
- `IntrinsicArgumentBinder` and `IntrinsicCallTail`: how one written argument becomes an operand, and what every call ends in
  (arity, class screen, predicates, cross rule, type, node);
- `IntrinsicCallBinder`: binds any function whose format is a list of operands from its row, and gives any other to its format
  binder. The target is that it reads each position's `Evaluation` (a value, a description, or a name of the stated name class);
- one format binder for each function whose format is `Phrased` or whose value is folded (§6.10), which reads the
  words and hands its operands to the same tail; `LengthBinder` holds the length of a description, which LENGTH and
  BYTE-LENGTH share with the width of an operand (`OperandWidth`).

### 5.6 Lowering

**The recipe table (built).** One `FunctionTable<FunctionRecipe>`, `FunctionRecipes.cs`, says how each function is emitted:

```csharp
internal delegate NumX ScaledBody(ScaledFunctionRenderer renderer, BoundIntrinsicCall call);
internal delegate EmitExpr ExpressionBody(DecimalFunctionRenderer renderer, BoundIntrinsicCall call);
internal delegate EmitExpr TextBody(TextFunctionRenderer renderer, BoundIntrinsicCall call);

internal closed record FunctionRecipe;
/// <summary>A numeric function: one body per carrier its profile declares.</summary>
internal sealed record NumericRecipe : FunctionRecipe
{   ScaledBody? Scaled; string? Wide; string? WholeAligned; string? ExactUnary; SdidiBody? NativeSdidi; SdidiBody? StandardSdidi;
    ExpressionBody? StandardExpression; Binary64Body? Binary64; TextBody? OfCharacters; }
internal sealed record CharacterRecipe(TextBody Value) : FunctionRecipe;
internal sealed record FoldedRecipe : FunctionRecipe;    // the binder folds every call; nothing reaches lowering
```

A numeric function has bodies on several carriers and, for the Int128 one, arguments taken its own way, so "by carrier" and "by hand" are
not two kinds of function: `Scaled` is code and the other columns are named bodies. `OfCharacters` is the string form of MAX and MIN. The
renderer executes a `CarrierChoice` against the recipe. How an SDIDI or a binary64 body takes its arguments is its intake (`SdidiIntake`,
`Binary64Intake`); the scale of the exact bodies' arguments and value follows from the shape. `FunctionRecipe.Checked` refuses a recipe whose
bodies are not the columns of the function's profile, when the table is built. All three back ends consume the emit tree these produce and are
not touched.

**The renderers (built).** `IntrinsicRenderer` dispatches and renders no function itself: the recipe and the `CarrierChoice` name the renderer.

| Type | Owns |
|---|---|
| `ScaledFunctionRenderer` | the `Scaled` bodies, each with its arguments taken its own way |
| `DecimalFunctionRenderer` | the SDIDI, exact wide, whole-value and run-time-scaled exact bodies, the standard-mode expressions, and the content a selection returns |
| `Binary64FunctionRenderer` | the binary64 bodies: the argument run, the argument-domain screen, the landing of the result |
| `TextFunctionRenderer` | the functions of characters or bits that need more than one body call |
| `FunctionNumericArguments`, `FunctionTextArguments` | the intakes of a numeric argument (each declares what it does to the value) and of a character argument |
| `FunctionArgumentLists` | written arguments beside the enumeration of a table(ALL) argument |
| `FunctionIntegerIntake` | the §2023:15.3 type-6 intake on every carrier |
| `FunctionSettings` | what a call takes from the program: the optional named arguments, the collating sequence, the classification, the locale |

A renderer takes the ones it needs by constructor; none holds `IntrinsicRenderer`. A function argument that is itself a function of characters renders
through `NumericRenderer.Intrinsics`, the one dispatch of the unit.

The integer intake of a position (`IntArg`, `IntArgWide`, `IntArgWideSaturating`) is chosen from `Position.Integer`
by one function, not in each arm.

### 5.7 Layers and dependency direction

| Layer | Owns | Reads |
|---|---|---|
| `Editions` | `IntrinsicFunction`, `FunctionDefinition` and its parts, `RuleRef`, the table | `ConstructRegistry`, `DialectBehaviors`, `EditionWindow` |
| `compiler.binding` | the four binders, the format binders, the type resolver, the argument screens | the definition |
| `compiler.bound` | `BoundIntrinsicCall`, `FormatBinding`, `NumericProfile` and its table, `FunctionCarrierLaw`, `ArgumentCarrier` | the definition |
| `lowering` | `FunctionRecipe` and its table, the renderers of §5.6, `FunctionDeviceText`, the `nameof` body constants | the definition, the profile, the law |
| `runtime` | the bodies | nothing of the compiler |

Each layer reads only layers above it in this table. `IntrinsicCarrierFacts` exists today because the bound layer may
not read the binder's catalog; with the definition in `Editions` it is deleted and the bound layer reads the row.

### 5.8 Written by hand, derived, generated

Written by hand: the 94 definition rows, the profile rows, the recipes, the binders, the bodies. Derived when a table
is built: the names of each edition, the clause number of a function at each edition, the set of functions a format
binder serves. Generated by a build step: nothing. The row is C# because its parts are typed references the build
checks (`Constructs.…`, closed records, `nameof`); a JSON source would need a schema and a generator to give the same
rows with weaker checks, and there is no reader of it outside C#.

### 5.9 What is deleted

`IntrinsicFunctionNames` (its row function), `IntrinsicSig` and `IntrinsicCatalog.Build`, `IntrinsicCarrierFacts`, `IntrinsicBind.Deferred`, the 24 properties of the call node, the citation regular
expressions and renumbering tables, and the drift tests that hold one part of the compiler to another. Each goes in the step that
removes the second home of the fact it guards. Three that carry "drift" in their name are tests of behavior and stay:
`IntrinsicCarrierAgreementDriftTests` runs the runtime bodies of one function on several carriers and compares their values,
`IntrinsicFloatLaneArgumentRunDriftTests` compiles a program per function, and `FunctionValueLaneDriftTests` holds the work bound's values at the
77-digit boundary. The tests that read the standard's text stay.

### 5.10 Earlier decisions

| Decision | In | This design |
|---|---|---|
| The catalog becomes `intrinsics.json` generating `IntrinsicCatalog.g.cs`; the argument schema joins the JSON row | `DESIGN-architecture-review.md` §8.3 (5) and the `IntrinsicArgumentRules` row of its table | Replaced: one hand-written C# row (§5.8), which carries the argument schema already; it moves to `Editions`. The content of the row is as decided there: arity, domain, windows, argument schema |
| One binder per family (`DateTimeIntrinsicBinder`, …) behind `IIntrinsicFamilyBinder` | the same, (5) | Replaced: one positional binder and one binder per irregular format (§5.5, built). A family is not what decides how a function binds; its format is |
| One renderer per family behind `IIntrinsicFamilyRenderer` | the same, the `IntrinsicRenderer` row | Replaced: one renderer per kind of recipe (§5.6) |
| The row names no runtime member; lowering names bodies through `nameof` constants | the same, (5) | Kept |
| Runtime types per family, both arms of a function adjacent | the same, (3); `DESIGN-runtime-library.md` §2.7 | Kept, not designed further here |
| The closed carrier's cases are the bound layer's `NumericLane`; `FunctionValueLane` has no second walk | the same, §8.5 | Extended: the function-level decision also has one statement (§5.4) |
| The rule families an emitter reads move to `compiler.bound` | the register | Narrowed for intrinsics: the definition moves to `Editions`, the profile and the law are in `compiler.bound`; nothing of the intrinsic family is left for PB2405 to move |
| The edition window of a function is the registry's kind of window | `DESIGN-edition-framework.md` §2.5 | Kept and extended to elements of a function (§5.3) |

## 6. The hard functions, worked

### 6.1 MAX: a selecting function

"The type of this function depends upon the argument types as follows" (§2023:15.59.1 p2; §1989:A.2.23.1 p1). The 2023
table has rows for index and national arguments that the 1989 table lacks. The row states one rule, the type of a
uniform list; the 1989 module's argument types (§1989:A.2.2) admit neither kind of operand, and at `--std 85` an index
data item is refused by the general rule on index data items before the function's row is asked.

```csharp
IntrinsicFunction.Max => new(Max, "MAX", Since1989,
    new Positional(Format(Max), [], Repeated: new(ArgClass.Polymorphic, Ar(Max, 1), Predicates: [NotStrongGroup(Ar(Max, 1))]),
        Cross: new(CrossArgRule.AllSameClass, Ar(Max, 2), ZeroLength: Ar(Max, 3, in2002: Absent))),
    new FollowsList(ListTypeRule.UniformClass),
    ResultLength.OfOneArgument, ValueSource.Arguments),

// compiler.bound
IntrinsicFunction.Max => new(ValueShape.Selection,
    Scaled | Wide | WholeAligned | NativeSdidi | StandardSdidi | Binary64, SdidiResult.Whole, ValueBound.ByArguments,
    StandardArgument.KeepsAllDigits),
```

"The returned value is the content of the argument-1 having the greatest value" (§2023:15.59.4 RV1), so `Decide` sends a
list that mixes a binary64 item with a fixed-point item to the SDIDI, where each argument keeps its own digits; that
is one arm of the law, reached through `Shape == Selection`. The string form (all arguments alphanumeric or national)
resolves to a character type, has no profile choice to make, and is the recipe's `OfCharacters`.

### 6.2 CONCAT and CONVERT: the class comes from the arguments

CONCAT is `Positional` with a repeated position of `ArgClass.Concat` and `FollowsList(ListTypeRule.NationalIfAny)`: "If
any argument is usage national, all arguments shall be usage national" (§2023:15.18.3 AR2). The resolver reads the whole
list and records `ListClass` on the call; the recipe reads `ListClass` to give a figurative constant its characters.

CONVERT is `Phrased`: argument-1, then format words. Its type is `FollowsDestination`, resolved by the one resolver
from `ConvertBinding.Destination`. The rules that key on the source format (§2023:15.19.3 AR7 for ANY) are code in its
format binder: a position's class cannot express "depends on the next word". CONVERT uses the hatch.

### 6.3 LENGTH: the argument is not evaluated

"Argument-1 shall be an alphanumeric, national, or boolean literal; a data item of any class or category; a based
entry; or a type-name" (§2023:15.50.3 AR1); in the 1989 module, "Argument-1 may be a nonnumeric literal or a data item
of any class or category" (§1989:A.2.19.3 AR1).

```csharp
IntrinsicFunction.Length => new(Length, "LENGTH", Since1989,
    new Phrased(Format(Length),
        [new(ArgClass.Unscreened, Ar(Length, 1), Evaluation.Description)], Repeated: null,
        Words: [new("PHYSICAL", Constructs.LengthPhysicalArgument2014)]),
    new FixedType(IntrinsicType.Integer), default, ValueSource.Arguments),
```

`Evaluation.Description` is what the operand-order pass, the type 6 classifier and the held-value mechanism ask
before they evaluate an argument; today each knows LENGTH by name or by the device form. The value is the length of
the description, or, for an item with OCCURS DEPENDING, a length computed at run time "in accordance with the rules
of the OCCURS clause for a sending data item" (§2023:15.50.4 RV4b). LENGTH and BYTE-LENGTH share one format binder,
which folds or builds a `LengthBinding`. They use the hatch.

### 6.4 FACTORIAL: the value outgrows its carrier

"Argument-1 shall be an integer greater than or equal to zero" (§2023:15.36.3 AR1). No rule bounds the value.

```csharp
IntrinsicFunction.Factorial => new(Factorial, "FACTORIAL", Since1989,
    new Positional(Format(Factorial), [new(ArgClass.Integer, Ar(Factorial, 1), Integer: IntegerDomain.NonNegative)]),
    new FixedType(IntrinsicType.Integer), default, ValueSource.Arguments),

IntrinsicFunction.Factorial => new(ValueShape.Other,
    Scaled | NativeSdidi | StandardSdidi, NativeSdidiResult: SdidiResult.Whole,
    Bound: ValueBound.ByFactorial, StandardArgument: StandardArgument.KeepsAllDigits),
```

`IntrinsicResultType.ValueMayLeaveCarrier` switches on `Bound` when the call is bound (INTEGER-OF-BOOLEAN's is `ByBooleanPositions`), because
it reads the argument's description, which the law does not; where that
does not prove the value fits Int128 `Decide` chooses
`OnSdidi`, whose native body is the exact one. The intake of the position follows from `IntegerDomain.NonNegative`.
Its facts are these two rows, one recipe and the bodies.

### 6.5 RANDOM: state

"In each case, subsequent references without specifying argument-1 return the next number in the current sequence"
(§2023:15.75.3 AR5). The row is `Positional` with one optional integer position and `ValueSource.RunUnitState`. That
column is what the type 6 classifier (`SameTerm`) and the operand-order pass read, so `OperandOrder`'s test of the name
RANDOM becomes a read of the column. The state itself is the run unit's (`RandomSequence`), a runtime matter.

### 6.6 INTEGER-OF-DATE: a domain that depends on the edition

The 1989 module requires of the year only that "It must be an integer greater than 1600" (§1989:A.2.16.3 AR1a);
COBOL 2002 says "It shall be an integer greater than 1600 and less than 10000" (§2002:15.36.2 AR1a).

```csharp
new(ArgClass.Integer, Ar(IntegerOfDate, 1),
    Integer: IntegerDomain.DateForm(yearBelow10000: DialectBehavior.IntegerDateFormBounded))
```

`definition.At(edition)` resolves the behavior to a `bool`; the binder puts no flag on the node, and the recipe
passes the resolved domain to the body. The compiler in the tree gives 3067672 for `INTEGER-OF-DATE (100000101)` at
`--std 85` and 0 at 2002 and 2023, on all three back ends, which is what the two texts require.

### 6.7 LOCALE-COMPARE: a locale

"Locale-name-1 shall be associated with a locale in the SPECIAL-NAMES paragraph" (§2023:15.51.3 AR4). The third
position is `new(ArgClass.LocaleName, Ar(LocaleCompare, 4), Evaluation.Name)`. The positional binder resolves a `Name`
position in the symbol table by the name class the `ArgClass` states and records a `LocaleBinding`; when the name is
omitted the binding says which category of the current locale applies. That category is a column of the row;
`BoundIntrinsicCall.CurrentLocaleCategory` is the row function for it today. The four
LOCALE functions, STANDARD-COMPARE and the EXCEPTION-FILE pair bind without a binder of their own.

### 6.8 NUMVAL: an exact parse

"The returned value is the numeric value represented by argument-1" (§2023:15.67.4 RV1). The profile is
`new(ValueShape.Parse, NativeSdidi | StandardSdidi)`.
`Decide`'s first arm returns `OnSdidi` for `ValueShape.Parse` in every arithmetic mode. The profile declares no `Scaled`
column, so a recipe that gave NUMVAL an Int128 body would be refused.

### 6.9 TRIM: rules that differ by edition

In COBOL 2014 the general format is `argument-1 [LEADING | TRAILING]` (§2014:15.89.1) and the function removes
spaces: "If argument-1 contains all spaces or argument-1 is of length zero, the returned value is of length zero"
(§2014:15.89.3 RV4). COBOL 2023 adds `[ argument-2 ] …` (§2023:15.96.2), where "argument-2 shall be a single
character" of argument-1's class (§2023:15.96.3 AR2).

```csharp
IntrinsicFunction.Trim => new(Trim, "TRIM", Since2014,
    new Phrased(Format(Trim),
        [new(ArgClass.AlphabeticAlphanumericOrNational, Ar(Trim, 1), Forms: OperandForms.DataItem)],
        Repeated: new(ArgClass.AlphabeticAlphanumericOrNational, Ar(Trim, 2, in2014: Absent),
            Predicates: [ExactWidth(1, Ar(Trim, 2, in2014: Absent))], IntroducedBy: Constructs.TrimArgument2_2023),
        Words: [new("LEADING"), new("TRAILING")],
        Cross: new(CrossArgRule.MatchArgument1, Ar(Trim, 2, in2014: Absent))),
    new FollowsArgument1(), ResultLength.PartOfArgument1, ValueSource.Arguments),
```

At `--std 2014` the row in force has no repeated position, so argument-2 is refused by the registry with the
construct's message; the binder's comparison of the dialect level with 2023 is deleted. `Ar(Trim, 2, in2014: Absent)`
is the renumbering table's entry for TRIM, in the row.

### 6.10 The escape hatch, counted

A format binder of its own: TRIM, FIND-STRING, SUBSTITUTE, CONVERT, MODULE-NAME, LENGTH, BYTE-LENGTH, NUMVAL-C,
TEST-NUMVAL-C, HIGHEST-ALGEBRAIC, LOWEST-ALGEBRAIC and SMALLEST-ALGEBRAIC: 12 functions, 8 binders. The other 82 bind
from their row. Today 21 functions enter a bespoke binder; the 9 that leave are those whose only irregularity is a
name position (the four LOCALE functions, STANDARD-COMPARE, EXCEPTION-FILE and EXCEPTION-FILE-N) or one optional
locale phrase (UPPER-CASE and LOWER-CASE). Whether those two bind from a row with one phrase word is the first thing
step 5 has to show.

Emission code of its own (a `ValueBody` or a `NumberBody` in the recipe): 69 functions, the 31 that return characters or bits and the 38 with
an Int128 body, several of which call a method they share (`PairScaled`, `SelectionScaled`, `AlignedScaled`, `TestDate`, …). The bodies of the
other 22 numeric functions are named in the row (E, PI, EXP and EXP10 have a standard-mode expression besides). 3 functions are folded in
every call.

## 7. Migration

Each step is one pull request on the branch of this chunk. "Neutral" means `python scripts/arch/compare_oracle.py`
reports no difference in the emitted trees and diagnostics of the conformance population, and the changed cases pass
on the C#, cecil and srm back ends in Debug and Release. Sizes are lines touched, counted from the files of §2.

| # | Step | Behavior | Files | Lines | Model |
|---|---|---|---|---|---|
| 1 | **The carrier law. Built** (§5.4). `FunctionValueLane.Of` and `IntrinsicRenderer.CarrierOf` call it; the name sets feed it | Neutral, and fixes PB8310, PB8311 and PB8312 | 9 | 1,100 | Opus |
| 2 | **The identity. Built** (§5.1). Every set, dictionary, label, arm and predicate of §2.2 is keyed by `IntrinsicFunction` | Neutral | 27 | 2,000 | Opus |
| 3 | **The profile and the recipe table. Built** (§5.4, §5.6). The derivation of every name set from its row was compared with the set before the set was deleted | Neutral | 30 | 3,000 | Opus |
| 4 | **The definition row.** Add `FunctionDefinition` in `Editions`; move the catalog rows, the names and the argument schemas into it, proved row by row equal to the old tables before they are deleted. One resolved type on the call. Delete `IntrinsicCarrierFacts` | Neutral, and fixes PB4125 | 18 | 2,300 | Opus for the types and ten rows, Sonnet for the other 84 |
| 5 | **Binding from the format.** `Evaluation` and name positions in the positional binder; `FormatBinding` in place of the node's properties; the binder split of §5.5; edition elements through the registry (TRIM's argument-2 gets a construct row). The sweep test of §3 (every function, every admitted operand form, three back ends) | Neutral in output; the wording of a refusal changes only where its note says so (PB7997's message reads the row) | 14 | 3,200 | Opus |
| 6 | **Typed citations.** `RuleRef` at the 99 call sites of `IntrinsicCitations`; delete the regular expressions and the renumbering tables | Neutral (the diagnostics of the oracle are the proof) | 6 | 900 | Sonnet |
| 7 | **The renderer split. Built** (§5.6): one renderer per kind of recipe. The integer intake chosen from the position is not: an arm still names `IntArg`, `IntArgWide` or `IntArgWideSaturating` | Neutral | 12 | 2,500 moved | Opus |

Order: 1, 2, 3, then 4, then 5; 6 and 7 are independent of each other and follow 4 and 3.

**Step 1 stands alone.** It removed the one duplication that was behavior and not data, and it is the place the open lane
defects are debugged.

**Stop after step 3** if the aim is the carrier class of defects only: after it, a numeric function's carriers are
one row, one recipe and one law, checked when the tables are built.

**Stop after step 4** if step 5's first slice shows that more than about 15 functions need a format binder, or that
the positional binder needs a callback per function to stay neutral. The definition row is then still the single
table of what the standard states, and the bespoke binders read it.

Steps 6 and 7 are worth doing only together with other work in the same files.

## 8. Risks, and what would show the design wrong

1. **The law may not be pure.** Settled by step 1: every arm is decided from the profile, the arguments' carriers, the
   arithmetic mode and the receiver's headroom.
2. **Prediction and rendering may differ beyond the exact family.** Settled by step 1: the family is decided from
   `ArgumentCarrier.Lane`, which both callers hold.
3. **The two contexts.** `ReceiverContext` and `LaneContext` stay two types that must say the same thing.
   This design does not unify them; it belongs to the numeric lanes. If most lane defects after step 1 are context
   disagreements, the next design to write is that one, not steps 4 to 7 of this.
4. **A derivation may not equal its set.** Settled by step 3: every name set is a function of `Shape` and `Columns` but one, the
   functions whose argument ARITHMETIC IS STANDARD does not round, which is the column `StandardArgument`.
5. **`Editions` grows.** The definition table brings about 600 lines and eight small types into the lowest assembly.
   If a row needs a type of the compiler (a `PicCategory`, a bound node), it has been given binding knowledge and the
   fact belongs in a binder.
6. **Step 5 is the largest and the least certain.** It rewrites the entry of a 3,652-line binder. Its neutrality
   rests on the oracle's diagnostics, so a refusal the conformance population never provokes is unguarded; the sweep
   test of that step is written first.
7. **Evidence against the whole design.** Classify the next twenty intrinsic defects as §3 does. If fewer than five
   fall under "impossible", "build" or "test", the structure was not the cause and the remaining steps should not be
   done.

## 9. Not checked

- Steps 4 to 7 were not prototyped.
- The counts of §2.2 come from pattern matching on string literals, not from the compiler's syntax trees.
- The split of the drift tests into 8 and 9 is from which files each test reads, not from reading each test.
- The 12 functions that keep a format binder were counted from the present binders;
  no row was written out for the other 82 functions.
- `DESIGN-locale-facility.md`, `docs/INTRINSICS_DESIGN.md` and the runtime bodies were not read for this design.
- Three probe programs were run (a 48-digit FACTORIAL through 18 functions; index arguments at `--std 85`; the integer
  date form at three editions and three back ends). They found no wrong answer and no illegal acceptance.
