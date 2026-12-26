# NixOS installs `doc` outputs into system-path (documentation.enable).
# Python 3.14's Doc/conf.py sets html_search_scorer relative to Doc/,
# while Sphinx 9.2 resolves it from the build root, so python3.doc fails
# with "No such file or directory: 'tools/static/search_scorer.js'".
{ ... }:

final: prev: {
  python3 = prev.python3.overrideAttrs (old:
    let
      oldPassthru = old.passthru or { };
    in
    {
      passthru = oldPassthru // {
        doc = oldPassthru.doc.overrideAttrs (docOld: {
          postPatch = (docOld.postPatch or "") + ''
            substituteInPlace Doc/conf.py \
              --replace-fail \
                'html_search_scorer = "tools/static/search_scorer.js"' \
                'html_search_scorer = "Doc/tools/static/search_scorer.js"'
          '';
        });
      };
    });
}
