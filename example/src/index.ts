import { Effect, Console } from "effect"

// A simple Effect that prints "Hello World" and returns a success message
const helloWorld = Effect.gen(function* () {
  yield* Console.log("Hello World from EffectTS!")
  yield* Console.log("This is a simple example of using Effect library")
  return "Successfully executed hello world program"
})

// Run the Effect synchronously
const result = Effect.runSync(helloWorld)
console.log(result)