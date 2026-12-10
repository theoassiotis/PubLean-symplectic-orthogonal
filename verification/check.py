"""Validate the source package without starting Lean or a comparator."""
from pathlib import Path
import argparse
import hashlib
import json
import re
import tomllib
from lean_lex import spans, token_hash, self_test

ROOT = Path(__file__).resolve().parents[1]
ALLOWED = {'propext', 'Classical.choice', 'Quot.sound'}
if not __debug__:
    raise SystemExit('Run Python without optimization.')

def load(path):
    return json.loads((ROOT/path).read_text())

def files():
    return [p for p in ROOT.rglob('*') if p.is_file() and
            not any(x in {'.lake', '.git', '__pycache__'} for x in p.relative_to(ROOT).parts)]

def validate():
    self_test()
    expected = {}
    for line in (ROOT/'verification/files.sha256').read_text().splitlines():
        digest, name = line.split('  ', 1)
        assert re.fullmatch('[0-9a-f]{64}', digest)
        p = ROOT/name
        assert p.resolve().is_relative_to(ROOT) and not p.is_symlink(), name
        assert hashlib.sha256(p.read_bytes()).hexdigest() == digest, name
        expected[name] = digest
    actual = {p.relative_to(ROOT).as_posix() for p in files()}
    assert actual == set(expected) | {'verification/files.sha256'}
    assert not (ROOT/'.github').exists()
    assert not any(p.is_symlink() for p in ROOT.rglob('*')
                   if not any(part in {'.lake', '.git', '__pycache__'}
                              for part in p.relative_to(ROOT).parts))
    lean = load('verification/lean-sources.json')
    assert set(lean) == {p.relative_to(ROOT).as_posix() for p in files() if p.suffix == '.lean'}
    holes = []
    for rel, record in lean.items():
        s = (ROOT/rel).read_text()
        assert token_hash(s) == record['executable_token_sha256'], rel
        assert hashlib.sha256(s.encode()).hexdigest() == record['sha256'], rel
        for kind, text in spans(s):
            if kind == 'identifier' and text in {'sorry', 'sorryAx', 'admit', 'axiom'}:
                holes.append((rel, text))
    ledger = load('verification/statements.json')['statements']
    names = {s['declaration'] for s in ledger}
    assert len(names) == len(ledger) == 23
    assert len(holes) == 23 and all(p == 'comparators/PaperComparator/Challenge.lean' and t == 'sorry' for p,t in holes)
    union = []
    for group in ['asymptotics', 'painleve', 'nanoda']:
        cfg = load(f'comparators/{group}.json')
        assert cfg['challenge_module'] == 'PaperComparator.Challenge'
        assert cfg['solution_module'] == 'PaperComparator.Solution'
        assert set(cfg['permitted_axioms']) == ALLOWED
        assert set(cfg['theorem_names']) <= names
        if group != 'nanoda':
            union.extend(cfg['theorem_names'])
    assert set(union) == names and len(union) == 23
    for mode in ['Challenge', 'Solution']:
        text = (ROOT/f'comparators/PaperComparator/{mode}.lean').read_text()
        for item in ledger:
            short = item['declaration'].split('.')[-1]
            start = re.search(r'(?m)^theorem '+re.escape(short)+r'\b', text).start()
            marker = ' := by\n  sorry' if mode == 'Challenge' else ' :=\n  SymplecticOrthogonal.'
            end = text.index(marker, start)
            assert token_hash(text[start:end]) == item['signature_token_sha256'], short
    snapshot = load('verification/source.json')
    assert (ROOT/'lean-toolchain').read_text().strip() == snapshot['lean']
    public = {p['name']:p for p in snapshot['external_packages']}
    for lock in ROOT.rglob('lake-manifest.json'):
        if '.lake' in lock.parts:
            continue
        for pkg in json.loads(lock.read_text())['packages']:
            if pkg['type'] == 'git':
                assert re.fullmatch('[0-9a-f]{40}', pkg['rev'])
                assert pkg['url'].startswith('https://github.com/')
                assert pkg['url'].split('/')[3] in {'leanprover','leanprover-community'}
                if lock.parent == ROOT:
                    assert pkg['rev'] == public[pkg['name']]['rev']
            else:
                assert pkg['type'] == 'path'
                target = (lock.parent/pkg['dir']).resolve()
                assert target.is_relative_to(ROOT) and target.is_dir(), (lock,pkg)
    modules = set()
    configs = [ROOT/'lakefile.toml', *ROOT.glob('vendor/*/lakefile.toml')]
    for config in configs:
        data = tomllib.loads(config.read_text())
        for req in data.get('require', []):
            if 'path' in req:
                target = (config.parent/req['path']).resolve()
                assert target.is_relative_to(ROOT) and (target/'lakefile.toml').is_file()
                assert tomllib.loads((target/'lakefile.toml').read_text())['name'] == req['name']
            else:
                assert req['git'].split('/')[3] in {'leanprover','leanprover-community'}
                assert re.fullmatch('[0-9a-f]{40}', req['rev'])
        for lib in data.get('lean_lib', []):
            directory = config.parent/lib.get('srcDir','.')
            for f in directory.rglob('*.lean'):
                if any(x in {'.lake','.git','vendor'} for x in f.relative_to(directory).parts):
                    continue
                modules.add('.'.join(f.relative_to(directory).with_suffix('').parts))
    missing = []
    for rel in lean:
        for imported in re.findall(r'(?m)^(?:public )?import (?:all )?([\w.]+)', (ROOT/rel).read_text()):
            if imported.split('.')[0] not in {'Mathlib','Lean','Lake','Std','Init','Batteries','Aesop','Qq','ProofWidgets','Plausible','ImportGraph','LeanSearchClient'} and imported not in modules:
                missing.append((rel, imported))
    assert not missing, missing
    for p in files():
        if p.suffix in {'.md','.lean','.json','.toml','.sh','.txt','.log','.cff'}:
            s = p.read_text()
            assert not re.search(r'github\.com/theoassiotis/(?:lean-|Lean)|/workspace/|/tmp/soa-|\b(?:checkpoint|author-approved|awaiting author|FIXME|TODO)\b', s, re.I), p
        if p.suffix == '.md':
            for link in re.findall(r'\]\(([^)]+)\)', p.read_text()):
                if re.match(r'https?://',link) or link.startswith('#'):
                    continue
                target = (p.parent/link.split('#')[0]).resolve()
                assert target.is_relative_to(ROOT) and target.exists(), (p,link)
    print(f'PASS: {len(expected)} file hashes, {len(lean)} Lean source contracts, 23 statements.')
    print('PASS: companion paths, import inventory, public pins, documentation links and content scan.')
    print('PASS: intentional challenge holes isolated; production sources contain no proof-hole or axiom declarations.')

def axioms(path):
    text = Path(path).read_text()
    found = re.findall(r"'([^']+)' depends on axioms:\s*\[([^\]]*)\]", text)
    expected = {s['declaration'] for s in load('verification/statements.json')['statements']}
    assert {n for n,_ in found} == expected
    assert all(set(a.replace(',',' ').split()) <= ALLOWED for _,a in found)
    print('PASS: all 23 reported transitive axiom sets satisfy the allowlist.')

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--axiom-log')
    args = parser.parse_args()
    axioms(args.axiom_log) if args.axiom_log else validate()
