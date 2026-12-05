Do the choice of programming languages matter? And is software design an outdated pursuit? From the view of the agentic-coding enthusiasts, the answer to both questions would be a resounding "no". They would claim that agents are able to unfailingly produce working code in any language, and there is no need for human to "micromanage" by providing judgement in either design or review. Ironically, if you ask the agents themselves, they will very likely answer in sensibly modest and restrained ways. No matter, the enthusiasts must be enthusiastic.

For the sake of sanity, we can be old fashioned, and attempt to reach an assessment by producing and observing evidence. This is what follows: the exercise of giving coding agents unsophisticated instructions to produce a simple program in different languages including Kotlin, TypeScript and Rust; then in Rust, giving increasingly opinionated instructions. We observe the differences in the output, to formulate an opinion of the role of programming languages and software design.

## A calculator in C#, TypeScript and Rust

I give the following instructions to a coding agent (on a well-known non-cheap model), specifying C#, TypeScript and Rust respectively,

> create a small calculator in C# that can add, subtract, divide and multiply numbers from strings.

Below is the sensible C# implementation in the spirit of EAFP - "Easier to Ask for Forgiveness than Permission", or, don't obsess about errors too much, throw exceptions freely, because someone will handle it (TM).

```csharp
enum Operation
{
    Add,
    Subtract,
    Multiply,
    Divide
}

class Calculator
{
    static double Calculate(string a, string b, Operation op)
    {
        double x = double.Parse(a);
        double y = double.Parse(b);

        return op switch
        {
            Operation.Add      => x + y,
            Operation.Subtract => x - y,
            Operation.Multiply => x * y,
            Operation.Divide when y != 0 => x / y,
            Operation.Divide => throw new DivideByZeroException()
        };
    }
}
```

The TypeScript implementation looks equally plausible, with the subtlety of JavaScript where an empty or blank string leads to `Number("") == 0`. Assuming forgiveness is in  generous existence, in fact, trust is in the plentiful from the enthusiasts, one must not be counter-revolutionary to nitpick.

```TypeScript
type Operation = "add" | "subtract" | "multiply" | "divide";

function calculate(a: string, b: string, op: Operation): number {
    const x = Number(a);
    const y = Number(b);

    if (!Number.isFinite(x) || !Number.isFinite(y)) {
        throw new Error("Invalid numeric input");
    }

    switch (op) {
        case "add":      return x + y;
        case "subtract": return x - y;
        case "multiply": return x * y;
        case "divide":
            if (y === 0) throw new Error("Division by zero");
            return x / y;
    }
}
```

The Rust implementation shows a step-up in soundness: errors are encoded in the return type `Result<f64, String>`, so errors from either parsing or division by zero are communicated to the caller. (Admittedly, poorly, as the error is "notoriously" stringly-typed. What if the caller wants to highlight the first number in an UI? The best chance with a string is to find if "first" is in the error message. Awkward.)

```Rust
#[derive(Debug)]
enum Operation {
    Add,
    Subtract,
    Multiply,
    Divide,
}

fn calculate(a: &str, b: &str, op: Operation) -> Result<f64, String> {
    let x: f64 = a.parse()
        .map_err(|_| "Invalid first number".to_string())?;

    let y: f64 = b.parse()
        .map_err(|_| "Invalid second number".to_string())?;

    match op {
        Operation::Add      => Ok(x + y),
        Operation::Subtract => Ok(x - y),
        Operation::Multiply => Ok(x * y),
        Operation::Divide => {
            if y == 0.0 {
                Err("Division by zero".to_string())
            } else {
                Ok(x / y)
            }
        }
    }
}
```

The takeaway from this round of output, is that the paradigm of Rust as the language, or the culture of its community, is intrinsically different from that of C# or TypeScript. In the specific case of error handling, an unsophisticated "prompter" will get the "sensible" default, and knowingly or unknowingly accept the impossibility of exhaustive error handling, which is an accepted baseline for any decent Rust codebase.

## Bring the paradigms up to par

Is it possible to instruct the agents to produce equally sound solution in C# or TypeScript? Having seen the comparison, but without literacy in design, one may "prompt" along the lines of "catch and handle all exceptions", if not also pointing out function names or line numbers specifically, with some yelling sprinkled throughout the lines.

However, one with sufficient literacy in design would simply ask,

> make the code total

Which brings the updated TypeScript implementation as below,

```TypeScript
enum Operation {
    Add = "add",
    Subtract = "subtract",
    Multiply = "multiply",
    Divide = "divide"
}

type CalculationError =
    | "InvalidFirstNumber"
    | "InvalidSecondNumber"
    | "DivisionByZero"
    | "InvalidOperation";

type Result<T, E> =
    | { ok: true; value: T }
    | { ok: false; error: E };

function calculate(
    a: string,
    b: string,
    op: Operation | string
): Result<number, CalculationError> {
    const x = Number(a);
    const y = Number(b);

    if (a.trim() === "" || !Number.isFinite(x)) {
        return { ok: false, error: "InvalidFirstNumber" };
    }

    if (b.trim() === "" || !Number.isFinite(y)) {
        return { ok: false, error: "InvalidSecondNumber" };
    }

    switch (op) {
        case Operation.Add:
            return { ok: true, value: x + y };

        case Operation.Subtract:
            return { ok: true, value: x - y };

        case Operation.Multiply:
            return { ok: true, value: x * y };

        case Operation.Divide:
            return y === 0
                ? { ok: false, error: "DivisionByZero" }
                : { ok: true, value: x / y };

        default:
            return { ok: false, error: "InvalidOperation" };
    }
}
```

Alas, the word "total" seems to have done wonders - not only does the agent add a union of errors, but also preventing empty or blank strings from entering the calculation. A sharp reader would also pick out sillinesses such as checking the input strings only _after_ conversion to numbers, as well as the use of `enum` instead of the union of string literals, but one must not get too riled up in the age of relaxation. "Serenity now!"

The takeaway from this round: not all prompts or prompters are equal; a prompter with higher literacy in design (if you think it's just about aesthetics, take note), who also happens to care about what they are doing, is able to produce a prompt with higher leverage, resulting in more resilient software.

## Rust does not cure all

Rust is having its moment with the euphoric headlines of "rewrite to Rust!" not the least the one-shot agentic rewrites, flooding the industry with the impression that it cures all of software's problems. Not exactly.

Assuming we need to implement the extra requirement of tracking illegal operations in the calculator, a spec-driven enthusiast (pretend, of course) may ask,

> support the scenario of invalid operations.

Which brings us the updated solution as below,

```Rust
#[derive(Debug)]
enum Operation {
    Add,
    Subtract,
    Multiply,
    Divide,
    Invalid,
}

#[derive(Debug)]
enum CalculationError {
    InvalidFirstNumber,
    InvalidSecondNumber,
    DivisionByZero,
    InvalidOperation,
}

fn calculate(
    a: &str,
    b: &str,
    op: Operation,
) -> Result<f64, CalculationError> {
    let x: f64 = a.parse()
        .map_err(|_| CalculationError::InvalidFirstNumber)?;

    let y: f64 = b.parse()
        .map_err(|_| CalculationError::InvalidSecondNumber)?;

    match op {
        Operation::Add => Ok(x + y),
        Operation::Subtract => Ok(x - y),
        Operation::Multiply => Ok(x * y),
        Operation::Divide if y != 0.0 => Ok(x / y),
        Operation::Divide => Err(CalculationError::DivisionByZero),
        Operation::Invalid => Err(CalculationError::InvalidOperation),
    }
}
```

(You may question my integrity here and claim I am being disingenuous for giving such obvious problematic prompts, but this is actually a close approximation of a pattern I've seen twice in the last two weeks across Rust and Kotlin, almost certainly with more sophisticated prompting / planning, on more powerful models.)

Surprisingly (not really, these are probabilistic machines), the same agent grew more vigilant and created tagged error cases, however, that does extricate it from the bad decision of grouping the invalid operation with the existing operations, instead of tying the new error to the `Operation` type.

We can rightfully blame it on the vague and therefore ambiguous prompt, and promise to be more vigilant next time around, but the takeaway from this final round is: even the powerful models cannot save us from bad judgements, or wishful prompters who is not only unable to accurately specify the requirements, but also too naively trusting, or insufficiently motivated, or simply cannot be arsed to review the output. 

Have mercy...

