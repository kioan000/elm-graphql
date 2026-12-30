// Builds and serves the examples with @elm-toolkit/webpack-elm-loader.
//
//     yarn examples          the development server, with hot reloading
//     yarn examples:build    a production build in dist/
//
// Two Elm projects live here: elm.json for the programs in src, and
// complex/elm.json for the complex example. Each has its own loader
// rule, because Elm runs in the folder of the elm.json it uses.

import { readFileSync } from 'node:fs'
import { resolve } from 'node:path'
import type { ElmLoaderOptions } from '@elm-toolkit/webpack-elm-loader'
import type { Compiler, Configuration } from 'webpack'
import type { Configuration as DevServerConfiguration } from 'webpack-dev-server'
import { elmBinary } from '../../scripts/tools.ts'

const here = import.meta.dirname
const complex = resolve(here, 'complex')
const template = resolve(here, 'index.html')

/**
 * Writes index.html from the template, with a script tag for each JavaScript
 * file of the main entry (whose names carry a content hash in production).
 * It stands in for html-webpack-plugin, whose dependencies have security
 * alerts that no release fixes (html-minifier-terser).
 */
class InjectScripts {
  readonly template: string

  constructor(template: string) {
    this.template = template
  }

  apply(compiler: Compiler) {
    const { Compilation, sources } = compiler.webpack
    compiler.hooks.thisCompilation.tap('InjectScripts', (compilation) => {
      // Rebuild when the template changes (devServer.watchFiles reloads the page).
      compilation.fileDependencies.add(this.template)
      compilation.hooks.processAssets.tap(
        { name: 'InjectScripts', stage: Compilation.PROCESS_ASSETS_STAGE_SUMMARIZE },
        () => {
          const scripts = [...(compilation.entrypoints.get('main')?.getFiles() ?? [])]
            .filter((file) => file.endsWith('.js'))
            .map((file) => `<script defer src="${file}"></script>`)
            .join('\n')
          const html = readFileSync(this.template, 'utf8').replace('</head>', `${scripts}\n</head>`)
          compilation.emitAsset('index.html', new sources.RawSource(html))
        }
      )
    })
  }
}

/** The loader rule for the Elm files of one project. */
function elmRule(cwd: string, include: string | undefined, exclude: string[]) {
  const options: ElmLoaderOptions = {
    cwd,
    // The compiler of package.json, the one the examples are written for.
    pathToElm: elmBinary,
    // The examples show the responses with Debug.toString, which --optimize forbids.
    optimize: false,
  }
  return {
    test: /\.elm$/,
    ...(include === undefined ? {} : { include }),
    exclude: [/elm-stuff/, /node_modules/, ...exclude],
    use: { loader: '@elm-toolkit/webpack-elm-loader', options },
  }
}

export default (_env: unknown, { mode = 'development' }: { mode?: 'development' | 'production' }) =>
  ({
    mode,
    context: here,
    entry: './index.ts',
    output: {
      path: resolve(here, 'dist'),
      filename: mode === 'production' ? '[name].[contenthash].js' : '[name].js',
      clean: true,
    },
    resolve: {
      extensions: ['.ts', '.js', '.elm'],
      // TypeScript rewrites the imports of .ts files to .js; find the .ts file.
      extensionAlias: { '.js': ['.ts', '.js'] },
    },
    module: {
      rules: [
        elmRule(complex, complex, []),
        elmRule(here, undefined, [complex]),
        // Only removes the types: `yarn typecheck` checks them.
        {
          test: /\.ts$/,
          exclude: /node_modules/,
          use: {
            loader: 'ts-loader',
            options: {
              transpileOnly: true,
              configFile: resolve(here, 'tsconfig.json'),
              compilerOptions: { noEmit: false },
            },
          },
        },
      ],
    },
    plugins: [new InjectScripts(template)],
    devServer: {
      hot: true,
      open: true,
      port: 8090,
      static: false,
      // The template is not a module, so hot updates cannot apply it: reload the page.
      watchFiles: [template],
    } satisfies DevServerConfiguration,
  }) satisfies Configuration
