// Copyright (c) 2026 Brent Rector. All rights reserved.
// Licensed under the Business Source License 1.1. See LICENSE file in the project root.
using System.Collections.Immutable;
using System.Runtime.CompilerServices;
using WiseOwl.Cobol.Compiler.Binding.Bound;

namespace WiseOwl.Cobol.Lowering.Tree;

/// <summary>
/// ⛔ THE ONE WAY A LOWERING MEMBER MAKES A NODE (kb/Work PB6838, PB6848; DESIGN-emit-tree.md §4): a per-unit context that allocates the unit's locals, labels and closure
/// environments (unique ids) and stamps every node's <see cref="EmitNode.Origin"/> with the innermost open <see cref="Family"/> scope. Each statement visitor arm opens
/// <c>using (b.Family(EmitFamily.Move))</c>; a renderer that makes another family's decision opens that family's scope around the nodes it builds, so cross-family use is
/// recorded by the code that makes the decision, at the moment it makes it. A node built outside every scope is an error at once: <see cref="Current"/> throws.
/// </summary>
public sealed class EmitBuilder
{
    private readonly List<EmitFamily> _families = [];
    private int _nextLocal, _nextLabel, _nextEnvironment, _nextLocalFunction;

    /// <summary>Open <paramref name="family"/>'s scope: every node built until the scope is disposed has it as its <see cref="EmitNode.Origin"/>. Scopes nest, and
    /// they close in the reverse of the order they opened.</summary>
    public FamilyScope Family(EmitFamily family)
    {
        if (family == EmitFamily.None) throw new ArgumentException("a family scope names a family", nameof(family));
        _families.Add(family);
        return new FamilyScope(this, _families.Count);
    }

    /// <summary>The family of the innermost open scope.</summary>
    /// <exception cref="InvalidOperationException">No scope is open: a node built here would carry no family.</exception>
    public EmitFamily Current => _families.Count > 0 ? _families[^1] : throw new InvalidOperationException("a node was built outside every EmitBuilder.Family scope");

    /// <summary>A scope closed by <see cref="IDisposable.Dispose"/>.</summary>
    public readonly struct FamilyScope : IDisposable
    {
        private readonly EmitBuilder _builder;
        private readonly int _depth;

        internal FamilyScope(EmitBuilder builder, int depth) => (_builder, _depth) = (builder, depth);

        /// <summary>Close the scope; one that is not the innermost open scope is a misnested use.</summary>
        public void Dispose()
        {
            if (_builder._families.Count != _depth) throw new InvalidOperationException("family scopes were closed out of order");
            _builder._families.RemoveAt(_depth - 1);
        }
    }

    // ── identities ───────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>A new local with the next id of the unit; <paramref name="name"/> is the name <c>CsNames.Allocate</c> gave it.</summary>
    public Local NewLocal(string name, EmitType type) => new(_nextLocal++, name, type);

    /// <summary>A new label with the next id of the unit.</summary>
    public LabelRef NewLabel(string name) => new(_nextLabel++, name);

    /// <summary>The id of a new closure environment, for <see cref="DisplayClass"/>, <see cref="Lambda"/> and <see cref="Captured"/>.</summary>
    public int NewEnvironment() => _nextEnvironment++;

    /// <summary>A new local function with the next id of the unit (kb/Work PB6907), for <see cref="LocalFunctionDecl"/> and <see cref="CallLocal"/>.</summary>
    public LocalFunction NewLocalFunction(string name, EmitType returns) => new(_nextLocalFunction++, name, returns);

    /// <summary>Stamp a declaration (or any other node built by its constructor) with the current family.</summary>
    public T Stamp<T>(T node) where T : EmitNode => (T)node.WithOrigin(Current);

    // ── places ───────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>A local as a place.</summary>
    public LocalPlace LocalAt(Local local) => new(local) { Origin = Current };
    /// <summary>A parameter as a place: its index and its declared name.</summary>
    public ParamPlace ParamAt(int index, string name, EmitType type) => new(index, name, type) { Origin = Current };

    /// <summary>The enclosing method's parameter at <paramref name="index"/>, named from inside one of its local functions (<see cref="EnclosingParamPlace"/>).</summary>
    public EnclosingParamPlace EnclosingParamAt(int index, string name, EmitType type) => new(index, name, type) { Origin = Current };
    /// <summary><c>this</c> as a place.</summary>
    public ThisPlace ThisAt(EmitType self) => new(self) { Origin = Current };
    /// <summary>A field as a place; <paramref name="instance"/> is null for a static field.</summary>
    public FieldPlace FieldAt(EmitExpr? instance, FieldRef field) => new(instance, field) { Origin = Current };
    /// <summary>An array element as a place.</summary>
    public ElementPlace ElementAt(EmitExpr array, EmitExpr index) => new(array, index) { Origin = Current };
    /// <summary>The location a by-reference value refers to.</summary>
    public DerefPlace DerefAt(EmitExpr byRef) => new(byRef) { Origin = Current };

    /// <summary>The temporary that holds <paramref name="value"/> where an access needs its address (<see cref="ValuePlace"/>, kb/Work PB6907).</summary>
    public ValuePlace ValueAt(EmitExpr value) => new(value) { Origin = Current };
    /// <summary>A captured variable of environment <paramref name="environment"/>.</summary>
    public CapturedPlace Captured(int environment, Local variable) => new(environment, variable) { Origin = Current };

    // ── expressions ──────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>A constant.</summary>
    public Constant Constant(EmitType type, object? value) => new(type, value) { Origin = Current };
    /// <summary>A <c>default(T)</c>.</summary>
    public DefaultValue Default(EmitType type) => new(type) { Origin = Current };
    /// <summary>The value at a place.</summary>
    public Load Load(EmitPlace place) => new(place) { Origin = Current };
    /// <summary>The address of a place.</summary>
    public AddressOf AddressOf(EmitPlace place, EmitRefKind kind = EmitRefKind.Ref) => new(place, kind) { Origin = Current };

    /// <summary>An out variable declaration (<c>out var name</c>): the out argument that declares <paramref name="local"/> (<see cref="AddressOf.Declares"/>).</summary>
    public AddressOf OutDeclaration(Local local) => new(LocalAt(local), EmitRefKind.Out) { Declares = true, Origin = Current };
    /// <summary>An assignment.</summary>
    public Store Store(EmitPlace place, EmitExpr value) => new(place, value) { Origin = Current };
    /// <summary>A call; <paramref name="receiver"/> is null for a static method.</summary>
    public Call Call(MethodTarget target, EmitExpr? receiver, params ImmutableArray<EmitExpr> args) => new(target, receiver, args) { Origin = Current };
    /// <summary>A base call (<see cref="Lowering.Tree.Call.IsBaseCall"/>): <paramref name="method"/>, declared by a base class of <paramref name="self"/>, run on <c>this</c> as declared.</summary>
    public Call BaseCall(ModuleType self, MethodTarget method, params ImmutableArray<EmitExpr> args) => new(method, Load(ThisAt(self)), args) { Origin = Current, IsBaseCall = true };
    /// <summary>A constructor's call of its base class's constructor (<see cref="ConstructorDecl.Base"/>).</summary>
    public BaseConstructorCall BaseConstructor(CtorRef ctor, params ImmutableArray<EmitExpr> args) => new(ctor, args) { Origin = Current };
    /// <summary>The <c>System.Type</c> of <paramref name="operand"/> (C# <c>typeof</c>).</summary>
    public TypeOf TypeOf(EmitType operand) => new(operand) { Origin = Current };
    /// <summary>A construction.</summary>
    public New New(CtorRef ctor, params ImmutableArray<EmitExpr> args) => new(ctor, args) { Origin = Current };
    /// <summary>A new array.</summary>
    public NewArray NewArray(EmitType element, EmitExpr length) => new(element, length) { Origin = Current };
    /// <summary>The argument at <paramref name="position"/> of a call of <paramref name="target"/>, left out so its parameter's declared default is passed (<see cref="OmittedArgument"/>, rule B20).</summary>
    public OmittedArgument Omitted(MethodTarget target, int position) =>
        new(EmitTypeText.Substitute(target.Definition.ParameterTypes[position], EmitTypeText.ArgumentsOf(target.Definition.DeclaringType), target.TypeArguments)) { Origin = Current };
    /// <summary>The argument at <paramref name="position"/> of a construction by <paramref name="ctor"/>, left out so its parameter's declared default is passed (<see cref="OmittedArgument"/>, rule B20).</summary>
    public OmittedArgument Omitted(CtorRef ctor, int position) =>
        new(EmitTypeText.Substitute(ctor.ParameterTypes[position], EmitTypeText.ArgumentsOf(ctor.DeclaringType), [])) { Origin = Current };
    /// <summary>An array of its elements.</summary>
    public SpanInit SpanInit(EmitType element, params ImmutableArray<EmitExpr> elements) => new(element, elements) { Origin = Current };

    public ArrayInit ArrayInit(EmitType element, params ImmutableArray<EmitExpr> elements) => new(element, elements) { Origin = Current };
    /// <summary>A property assignment of an initializer.</summary>
    public PropertyInit PropertyInit(PropertyRef property, EmitExpr value) => new(property, value) { Origin = Current };
    /// <summary>A field assignment of an initializer.</summary>
    public FieldInit FieldInit(FieldRef field, EmitExpr value) => new(field, value) { Origin = Current };
    /// <summary>A construction with member assignments.</summary>
    public ObjectInit ObjectInit(New construction, params ImmutableArray<MemberInit> inits) => new(construction, inits) { Origin = Current };
    /// <summary>A record copy with init setters called.</summary>
    public CloneWith CloneWith(EmitExpr record, params ImmutableArray<PropertyInit> inits) => new(record, inits) { Origin = Current };
    /// <summary>A conversion; <paramref name="userMethod"/> only for <see cref="ConversionKind.UserDefined"/>.</summary>
    public Conversion Convert(EmitExpr operand, EmitType to, ConversionKind kind, bool isImplicit = false, MethodRef? userMethod = null) =>
        new(operand, to, kind, isImplicit, userMethod) { Origin = Current };
    /// <summary>A unary operator.</summary>
    public Unary Unary(UnaryOp op, EmitExpr operand) => new(op, operand) { Origin = Current };
    /// <summary>A binary operator.</summary>
    public Binary Binary(BinaryOp op, EmitExpr left, EmitExpr right, bool isChecked = false) => new(op, left, right, isChecked) { Origin = Current };
    /// <summary>A short-circuit operator over <paramref name="left"/> and <paramref name="right"/>; an operand that is itself a chain of the same operator joins this one,
    /// since <c>(a || b) || c</c> and <c>a || (b || c)</c> are the one test <c>a || b || c</c> (each operand runs only while none before it has decided).</summary>
    public Logical Logical(LogicalOp op, EmitExpr left, EmitExpr right) => Logical(op, [left, right]);
    /// <summary>A short-circuit operator over <paramref name="operands"/>, two or more, each a chain of the same operator flattened into this one.</summary>
    public Logical Logical(LogicalOp op, params ReadOnlySpan<EmitExpr> operands)
    {
        if (operands.Length < 2) throw new ArgumentException($"a {op} chain has at least two operands", nameof(operands));
        var flat = ImmutableArray.CreateBuilder<EmitExpr>(operands.Length);
        foreach (var operand in operands)
            if (operand is Logical same && same.Op == op) flat.AddRange(same.Operands);
            else flat.Add(operand);
        return new(op, flat.DrainToImmutable()) { Origin = Current };
    }
    /// <summary>The chain of <paramref name="op"/> over <paramref name="operands"/>, one or more: a single operand is itself, no chain.</summary>
    public EmitExpr Chain(LogicalOp op, IReadOnlyList<EmitExpr> operands) => operands.Count switch
    {
        0 => throw new ArgumentException($"a {op} chain has an operand", nameof(operands)),
        1 => operands[0],
        _ => Logical(op, [.. operands]),
    };
    /// <summary>A conditional expression.</summary>
    public Conditional Conditional(EmitExpr condition, EmitExpr whenTrue, EmitExpr whenFalse) => new(condition, whenTrue, whenFalse) { Origin = Current };
    public ArrayLength ArrayLength(EmitExpr array) => new(array) { Origin = Current };
    public PostIncrement PostIncrement(Local local) => new(LocalAt(local)) { Origin = Current };
    /// <summary><c>receiver[index] op= value</c> through an indexer's accessors.</summary>
    public IndexerCompound IndexerCompound(EmitExpr receiver, MethodTarget getter, MethodTarget setter, EmitExpr index, BinaryOp op, EmitExpr value) =>
        new(receiver, getter, setter, index, op, value) { Origin = Current };
    /// <summary><c>variable++</c> of a captured variable (or any variable place the checker admits).</summary>
    public PostIncrement PostIncrement(EmitPlace place) => new(place) { Origin = Current };
    public IsPattern IsPattern(EmitExpr operand, EmitPattern pattern, Local? designation = null) => new(operand, pattern, designation) { Origin = Current };
    public PropertyPattern PropertyPattern(params ImmutableArray<PropertySubpattern> subpatterns) => new(subpatterns) { Origin = Current };
    public VarPattern VarPattern() => new() { Origin = Current };
    public PropertySubpattern Subpattern(PropertyRef property, EmitPattern pattern) => new(property, pattern) { Origin = Current };
    public NullConditionalGet NullConditionalGet(EmitExpr receiver, MethodRef getter) => new(receiver, getter) { Origin = Current };
    public Coalesce Coalesce(EmitExpr left, EmitExpr right) => new(left, right) { Origin = Current };
    public ThrowExpr ThrowExpr(EmitExpr exception, EmitType valueType) => new(exception, valueType) { Origin = Current };
    /// <summary>A type test.</summary>
    public IsType IsType(EmitExpr operand, EmitType tested) => new(operand, tested) { Origin = Current };
    /// <summary><c>x is null</c>, or <c>x is not null</c> when <paramref name="negated"/>.</summary>
    public IsNull IsNull(EmitExpr operand, bool negated = false) => new(operand, negated) { Origin = Current };
    /// <summary>A safe cast.</summary>
    public AsType AsType(EmitExpr operand, EmitType target) => new(operand, target) { Origin = Current };
    /// <summary>A string concatenation.</summary>
    public StringConcat Concat(params ImmutableArray<EmitExpr> parts) => new(parts) { Origin = Current };
    /// <summary>A constant pattern.</summary>
    public ConstantPattern ConstantPattern(Constant value) => new(value) { Origin = Current };
    /// <summary>A relational pattern.</summary>
    public RelationalPattern RelationalPattern(BinaryOp op, Constant bound) => new(op, bound) { Origin = Current };
    /// <summary>A conjunction of two patterns.</summary>
    public AndPattern AndPattern(EmitPattern left, EmitPattern right) => new(left, right) { Origin = Current };
    /// <summary>A type pattern.</summary>
    public TypePattern TypePattern(EmitType tested) => new(tested) { Origin = Current };
    /// <summary>A disjunction of two patterns.</summary>
    public OrPattern OrPattern(EmitPattern left, EmitPattern right) => new(left, right) { Origin = Current };
    /// <summary>A switch-expression arm.</summary>
    public SwitchArm SwitchArm(EmitPattern pattern, EmitExpr value) => new(pattern, value) { Origin = Current };
    /// <summary>A switch expression.</summary>
    public SwitchExpr SwitchExpr(EmitExpr subject, ImmutableArray<SwitchArm> arms, EmitExpr @default) => new(subject, arms, @default) { Origin = Current };
    /// <summary>A lambda.</summary>
    public Lambda Lambda(int? environment, ImmutableArray<ParameterDecl> parameters, Block body, EmitType delegateType, bool isStatic) =>
        new(environment, parameters, body, delegateType, isStatic) { Origin = Current };
    /// <summary>A call of a local function (<see cref="LocalFunctionCall"/>), every argument written.</summary>
    public LocalFunctionCall CallLocal(LocalFunction function, params ImmutableArray<EmitExpr> args) => new(function, args) { Origin = Current };
    /// <summary>A method as a delegate (<see cref="Tree.MethodGroup"/>): a static one with no <paramref name="receiver"/>, an instance one bound to the object it evaluates to.</summary>
    public MethodGroup MethodGroup(MethodRef method, EmitType delegateType, EmitExpr? receiver = null) => new(method, delegateType, receiver) { Origin = Current };
    /// <summary>Text an unconverted emitter wrote as an expression (the hatch). Made by the recorder, never by a converted member.</summary>
    public UnconvertedExpr UnconvertedExpr(ImmutableArray<RecordedOperation> recording, string site, EmitType declaredType) => new(recording, site, declaredType) { Origin = Current };

    /// <summary>⛔ UNCONVERTED TEXT AS AN OPERAND OF A CONVERTED NODE (kb/Work PB6863; the migration hatch's expression door): <paramref name="text"/>, which an emitter
    /// that is not converted yet wrote or returned, becomes an <see cref="UnconvertedExpr"/> of type <paramref name="type"/> that replays it, its holes (<see cref="EmitHole"/>)
    /// resolved. A text that is nothing but one hole is that node itself, so a node that crossed into text and back is not wrapped. Each call is a raw-text site the analyzer
    /// refuses in a Converted family's members (WOCA0006).</summary>
    public EmitExpr Text(string text, EmitType type, [CallerFilePath] string file = "", [CallerMemberName] string member = "")
    {
        EmitHole.Check(text);
        if (EmitHole.TryExpression(text, out var node)) return node;
        var line = EmitHole.Has(text)
            ? new RecordedOperation(RecordedKind.Line, EmitHole.Resolve(text, out var holes), Holes: holes)
            : new RecordedOperation(RecordedKind.Line, text);
        return UnconvertedExpr([line], SiteName.Of(file, member), type);
    }

    // ── statements ───────────────────────────────────────────────────────────────────────────────────────────────────────────────────────────

    /// <summary>A block.</summary>
    public Block Block(params ImmutableArray<EmitStmt> statements) => new(statements) { Origin = Current };
    /// <summary>A local's declaration.</summary>
    public LocalDecl LocalDecl(Local local, EmitExpr? init = null) => new(local, init) { Origin = Current };
    /// <summary>The declaration of a local function (<see cref="Tree.LocalFunctionDecl"/>).</summary>
    public LocalFunctionDecl LocalFunctionDecl(LocalFunction function, ImmutableArray<ParameterDecl> parameters, Block body) => new(function, parameters, body) { Origin = Current };
    /// <summary>An expression statement.</summary>
    public ExprStmt Do(EmitExpr expr) => new(expr) { Origin = Current };
    /// <summary>An <c>if</c>.</summary>
    public If If(EmitExpr condition, Block then, Block? otherwise = null) => new(condition, then, otherwise) { Origin = Current };
    /// <summary>A <c>while</c>.</summary>
    public While While(EmitExpr condition, Block body) => new(condition, body) { Origin = Current };
    /// <summary>A <c>for</c> whose declaration states the variables of <paramref name="init"/>, in order.</summary>
    public For For(ImmutableArray<LocalDecl> init, EmitExpr condition, EmitExpr step, Block body) => new(init, condition, step, body) { Origin = Current };
    /// <summary>A <c>do … while</c>.</summary>
    public DoWhile DoWhile(Block body, EmitExpr condition) => new(body, condition) { Origin = Current };
    /// <summary>An endless loop.</summary>
    public Loop Loop(Block body) => new(body) { Origin = Current };
    /// <summary>A section of an <c>int</c> switch.</summary>
    public SwitchSection Section(ImmutableArray<int> values, Block body) => new(values, body) { Origin = Current };
    /// <summary>An <c>int</c> switch.</summary>
    public Switch Switch(EmitExpr value, ImmutableArray<SwitchSection> sections, Block? otherwise = null) => new(value, sections, otherwise) { Origin = Current };
    /// <summary>A section of a string switch.</summary>
    public StringSwitchSection StringSection(ImmutableArray<SwitchCase> cases, Block body) => new(cases, body) { Origin = Current };
    /// <summary>A section of a string switch reached by constant values.</summary>
    public StringSwitchSection StringSection(ImmutableArray<string> values, Block body) =>
        StringSection([.. values.Select(v => (SwitchCase)Case(v))], body);
    /// <summary><c>case "value":</c>.</summary>
    public ConstantCase Case(string value) => new(Constant(new PrimitiveType(Primitive.String), value)) { Origin = Current };
    /// <summary><c>case var _ when guard:</c>.</summary>
    public GuardCase GuardCase(EmitExpr guard) => new(guard) { Origin = Current };
    /// <summary>A string switch.</summary>
    public StringSwitch StringSwitch(EmitExpr value, ImmutableArray<StringSwitchSection> sections, Block? otherwise = null) => new(value, sections, otherwise) { Origin = Current };
    /// <summary>A label.</summary>
    public Label Label(LabelRef target) => new(target) { Origin = Current };
    /// <summary>A jump.</summary>
    public Goto Goto(LabelRef target) => new(target) { Origin = Current };
    /// <summary>A return.</summary>
    public Return Return(EmitExpr? value = null) => new(value) { Origin = Current };
    /// <summary>A throw.</summary>
    public Throw Throw(EmitExpr exception) => new(exception) { Origin = Current };
    /// <summary>A rethrow.</summary>
    public Rethrow Rethrow() => new() { Origin = Current };
    /// <summary>A catch clause.</summary>
    public CatchClause Catch(EmitType exceptionType, Local? variable, EmitExpr? filter, Block body) => new(exceptionType, variable, filter, body) { Origin = Current };
    /// <summary>An exception region.</summary>
    public Try Try(Block body, ImmutableArray<CatchClause> catches, Block? @finally = null) => new(body, catches, @finally) { Origin = Current };
    /// <summary>A COBOL statement boundary.</summary>
    public StatementScope Statement(StatementSpan span, Block body) => new(span, body) { Origin = Current };
    /// <summary>A closure environment around <paramref name="scope"/>.</summary>
    public DisplayClassDecl DisplayClass(int id, ImmutableArray<Local> fields, bool capturesThis, Block scope, ImmutableArray<CapturedParameter> parameters = default) =>
        new(id, fields, capturesThis, scope) { Parameters = parameters.IsDefault ? [] : parameters, Origin = Current };
    /// <summary>⛔ UNCONVERTED TEXT AS A STATEMENT (the migration hatch's statement door, the sibling of <see cref="Text"/>): one line of C# statement text a producer that is
    /// not converted yet still renders, its holes (<see cref="EmitHole"/>) resolved, as the <see cref="UnconvertedStatements"/> the C# printer replays and the IL printer refuses.
    /// A lowering places it among its returned statements where the text stood. Each call is a raw-text site the analyzer refuses in a Converted family's members (WOCA0006),
    /// and the door dies with the hatch at the switchover.</summary>
    public UnconvertedStatements TextStatement(string line, [CallerFilePath] string file = "", [CallerMemberName] string member = "")
    {
        EmitHole.Check(line);
        var operation = EmitHole.Has(line)
            ? new RecordedOperation(RecordedKind.Line, EmitHole.Resolve(line, out var holes), Holes: holes)
            : new RecordedOperation(RecordedKind.Line, line);
        return new UnconvertedStatements([operation], SiteName.Of(file, member)) { Origin = EmitFamily.Unconverted };
    }

    /// <summary>Attach a comment to a statement: a copy of the same kind.</summary>
    public EmitStmt Commented(EmitStmt statement, string text, CommentPlacement placement = CommentPlacement.EndOfLine) =>
        statement.WithComment(new Comment(text, placement) { Origin = Current });
}
