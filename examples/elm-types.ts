// The types of the JavaScript that @elm-toolkit/webpack-elm-loader makes from
// an Elm module: an `Elm` object with a field for each program. elm.d.ts gives
// these types to every import of an .elm file.

/** A port: Elm sends through `subscribe`, JavaScript sends through `send`. */
export type ElmPort = {
  subscribe: (callback: (value: unknown) => void) => void;
  send?: (value: unknown) => void;
};

/** A running Elm program. */
export type ElmApp = { ports: Record<string, ElmPort | undefined> };

/** What an import of an .elm file gives. */
export type ElmModule = {
  Elm: Record<string, { init: (options: { node?: HTMLElement; flags?: unknown }) => ElmApp } | undefined>;
};
