+++
date = '2025-08-17T10:32:22+02:00'
draft = true
title = 'Why Rust on Embedded is Interesting'
+++

I'm somewhat new to Rust, having been using it for some things at work, but not a lot.
I'm 100% new to embedded though, and have never touched it before recently.

So why did I fall head first into the world of embedded development in Rust?
What perspectives can a Rust newbie have on applying Rust in a field he knows
nothing about. I'll try to answer these questions in post :)

Just FYI, I'm likely to get some things wrong or not 100% correct in all the excitement.

## My perspective

I'm not new to building software, just somewhat new to Rust and entirely new
to embedded development. When I get interested in something new, like I did with
Embedded Rust, my hyperfocus tends to kick in and I spend an inordinate amount of time
reading and absorbing whatever new thing has caught my attention. This time around
I figured I'd try blogging about it as well.

I think my perspective in this is that of a developer getting enamored by a
new field of programming he has little experience with. In my mind I see things
with a very naive and unencumbered way. This is what makes new things exciting,
all the things that are not known yet. All the things left to learn and figure out.

## How I found embedded Rust

I was at a OT Cybersecurity meetup. In this context OT
means [Operational Technology](https://en.wikipedia.org/wiki/Operational_technology)
which is different from IT, the field I have spent my career in so far. Think
industrial equipment that runs power plants, factories, oil rigs, ... People there were talking
about working on protecting equipment that is already 20 years old that you cannot just replace.
It would costs millions in lost revenue to shut down for even a few hours. So the OT cybersec
people have to get creative in their network segregation and are have to do lots
of workarounds to protect ancient equipment on the network while still being open
enough for the equipment to do its job. There were apparently servers running
ancient Windows versions to run control software for even older industrial
equipment and people trying their best to keep the networks secure and operational.

I started to think about how to even get started to make a device that could
deployed on an oil rig and then run there for years with no to minimal
maintenance in an harsh environment. Would have to be something quite different
than software running on a server in a datacenter where the environment is strictly
controlled, you can view the logs of your software on a log service, you can connect
to the server and debug your software live and if anything should happen to your
server or your software can just run it somewhere else without much trouble. For
industrial deployments it is the opposite, your devices runs somewhere that is
difficult to get to, you cannot log into it, it has to endure a harsh variable
environment and keep running for years without any maintenance and if it stops
working something else that is probably expensive will also stop working properly.
To me this environment sounded like this kind of environment where Rust and Linux
would be great options to build on.

Later I found some article about embedded Rust when I read [This week in Rust](https://this-week-in-rust.org/).
I don't remember which article it was, but what I read connected with the thoughts
about building a device + software that runs for years deployed out in the field
and just keeps chugging along and doing its job. Something really robust with software
that just keeps working. Something built in Rust running on a microcontroller.

## Why Rust on Embedded is Interesting

If you want to do embedded development the languages you are likely to use are
C and C++. I'm not going to rehash the C vs Rust discussion, but I think it is fair to say
that both C and C++ can just about anything, but they also require a lot of the
programmer to be used safely. Safety and robustness are important for embedded,
especially if in an industrial setting.

I know that Go, Python, Zig and probably many other languages can be used for embedded.
Rust just seems really well suited and useful. Yes, I'm biased. Not because I think Rust
is the greatest language ever, it has its flaws and annoyances like all other languages.
But it is a very useful language that is applicable in a lot of different domains,
and it is ready to be used to build things today.

### Toolchain

You can use the full Rust toolchain :D Cargo for managing dependencies and builds,
using [probe-rs](https://probe.rs/) to work with the microcontrollers. Not much else to say
here really. probe-rs is fantastic and having the full Rust toolchain available
is a boon.

When I want to test some code on my Microbit v2 I just connect it to USB and
start coding. Then building, flashing and running my code on the microcontroller
is as simple as `cargo run`! Thats it! Of course after setting up my [Embed.toml](https://probe.rs/docs/tools/cargo-embed/)
file for my project. But still, you just use the standard Rust toolchain.

### Ecosystem

A bunch of clever people have built a Hardware Abstraction Layer (HAL)
named [embedded-hal](https://github.com/rust-embedded/embedded-hal). It is not
actually a HAL, it is a well thought out collection of traits that can be
used to implement a HAL. It effectively binds all (or almost all) of the embedded
Rust crates together, hundreds of them built by different people are compatible
and composable thanks to the traits in embedded-hal. That is
nothing short of fantastic! That is how ecosystems get built and can compound
over time.

Using the well though out traits in the emdedded-hal crate different crates can
written by completely different people be used together in a safe manner. They
can be stacked on top of each other, a crate for a specific peripheral, aka Peripheral
Access Crate (PAC), can be used in a HAL for a specific hardware which can again
be used in a Board Support Package (BSP) that provices a high level API for a specific
board, such as the [Microbit v2](https://microbit.org/new-microbit/).

### Compile time errors

Crates written for embedded Rust are generally taking care to wrap up
`unsafe {}` blocks in typesafe APIs. This generally means that a lot of common
errors and simple mistakes in development can be caught at compile time, rather than
runtime. A simple example being accidentally trying to use an output pin as an input pin. With a
typesafe API it typesystem will just not let you do it.

TODO: Example code from Microbit book.

The runtime environment inside a microcontroller is all bunch of mutable state!
You generally don't run on an OS, your code is the boss. Nothing is configured
by default, you have to set everything up and make sure to configure all your pins
correctly and configure your peripherals correctly using the correct pins.
If you don't your program will likely crash at an inconvenient time. So writing my own firmware
on top of crates that expose type safe APIs so that the very strict compiler
can tell me about all the things I have not fixed or considered yet in my code is great.
It is compiler driven development for embedded, and I can spend more time getting things
right with help from the compiler. More of my debug time can be used to solve logic
bugs or improve UX instead of debugging the minutiae of how to set up all the
pins and peripherals I need.

### Why Rust for embedded?

People that know much more about Rust and other programming languages have already
written at length about "Why Rust". So I'll skip that, instead I'll go over the
different parts makes Rust a great fit for embedded development.

Rust can compile and run without its standard library. Using `no_std` code in Rust
means that you can compile a program without the standard library and without an
allocator. This means being able to run in microcontrollers with just a few hundred
kilobytes of memory.

Zero cost abstractions

- macro system
  - marking interrupt functions, #[interrupt]
    - compiler sets up the whole interrupt and makes sure the function cannot
      be called from normal code
  - macro rules, rprintln!() making it convenient to print over RTT without
    pushing the full string content into the firmware!
- TODO: Link to example in Microbit book.
- const
  - const evaluation: constants are evaluated at compile time.
    - useful for doing complex setups for different boards at compile time.
  - const generics
    - Can use const values as generic parameters. Improves things such as heapless
      that let you have collections on the stack, without heap allocations.
    - Fixed size collections with compile time know sizes.
    - Can express hardware constraints in the typesystem

Fearless concurrency

- TODO: link to example from Microbit book.

Async programming directly on hardware without an OS!

- Embassy
- RTIC

### Embedded Rust is already in production

Embedded Rust is already in production! Check out [this blogpost](https://onevariable.com/blog/embedded-rust-production/).
I won't repeat too much, but a few a worth a mention in my view.

Volvo is using Rust for a [low-power ECU](https://tweedegolf.nl/en/blog/137/rust-is-rolling-off-the-volvo-assembly-line)
in their newer cars.
Samsung is using Rust for [smart home automation](https://developer.samsung.com/smartthings/blog/en/2021/10/21/accelerating-home-automation-at-smartthings-with-rule-engine).
GAMA Space is using Rust for controlling [solar sails](https://filtra.io/rust/interviews/gama-sep-23).

### Recap

I find embedded Rust facinating and it makes me want to try and build things
in Rust on embedded devices because

- Memory safe by default.
-
- Has a lot of great tooling that makes development simpler and more fun.
- Great ecosystem of crates that are trait compatible
- Type safe crates for embedded means catching many more issues at compile time.
- Language designed for safety and correctness naturally aligns with embedded.

### My project

Seeing how far I get in building a proof of concept of a battery driven IoT Gateway
for boats. It is probably more difficult than I think, but at least I'll learn something.

### Learning resources

There are lots of books, resources and things to learn. [awesome-embedded-rust](https://github.com/rust-embedded/awesome-embedded-rust?tab=readme-ov-file#books-blogs-and-training-materials) is a great place to start.

Lots of online books for learning. Many practical books to get started with relatively
cheap development boards.

- [The Embedded Rust Book](https://doc.rust-lang.org/beta/embedded-book/intro/index.html)
- [Rust Embedded MB2 Discovery Book](https://docs.rust-embedded.org/discovery-mb2/)
