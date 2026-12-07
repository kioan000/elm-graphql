// Every import of an .elm file gives an `Elm` object; see elm-types.ts.
declare module "*.elm" {
  export const Elm: import("./elm-types.ts").ElmModule["Elm"];
}
