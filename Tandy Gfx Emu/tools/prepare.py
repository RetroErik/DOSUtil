"""Create a separate, verified AGI demo copy. Never edit the input.
By Dag Erik Hagesæter / Retro Erik using Codex in VS Code
"""
import argparse
import hashlib
import json
from pathlib import Path
import shutil

ROOT = Path(__file__).resolve().parents[1]

def sha(data):
    return hashlib.sha256(data).hexdigest()

def prepare(source, output):
    source, output = source.resolve(), output.resolve()
    if output.exists():
        raise ValueError('Output already exists; choose a new separate directory')
    if source == output or source in output.parents or output in source.parents:
        raise ValueError('Input and output must be separate, non-nested directories')
    if ROOT not in output.parents:
        raise ValueError('Keep the prepared copy inside the Tandy Gfx Emu project')
    profile = json.loads((ROOT / 'profiles/demo5.json').read_text())
    inventory = {}
    for name, expected in profile['files'].items():
        data = (source / name).read_bytes()
        if sha(data) != expected:
            raise ValueError(f'Unsupported original {name}: SHA256 {sha(data)}')
        inventory[name] = sha(data)
    overlay = (ROOT / 'bin/AGI2425.OVL').read_bytes()
    if len(overlay) != 512:
        raise ValueError('Invalid replacement overlay size; rebuild first')
    patched = bytearray((source / 'AGI').read_bytes())
    for change in profile['patches']:
        offset = int(change['offset'], 16)
        old, new = bytes.fromhex(change['before']), bytes.fromhex(change['after'])
        if len(old) != len(new) or patched[offset:offset+len(old)] != old:
            raise ValueError(f'Patch precondition failed at {offset:04X}')
        patched[offset:offset+len(old)] = new
    output.mkdir(parents=True)
    try:
        for name in profile['files']:
            shutil.copyfile(source / name, output / name)
        (output / 'AGI').write_bytes(patched)
        (output / 'JR_GRAF.OVL').write_bytes(overlay)
        shutil.copyfile(ROOT / 'bin/TGE.COM', output / 'TGE.COM')
        (output / 'PATCHLOG.JSON').write_text(json.dumps({
            'profile': profile['id'], 'original': inventory,
            'patched_AGI': sha(patched), 'replacement_overlay': sha(overlay),
            'restoration': 'Use the untouched original directory. Delete this separate copy to undo.'
        }, indent=2) + '\n')
    except Exception:
        # Keep an incomplete output visible for diagnosis; do not delete user data.
        raise
    for name, digest in inventory.items():
        if sha((source / name).read_bytes()) != digest:
            raise RuntimeError(f'Original changed during preparation: {name}')
    print(f'Prepared {profile["id"]}: {output}')
    print('Run TGE from that directory; original files verified unchanged.')

if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('source', type=Path)
    parser.add_argument('output', type=Path)
    args = parser.parse_args()
    try:
        prepare(args.source, args.output)
    except (OSError, ValueError) as exc:
        parser.exit(1, f'ERROR: {exc}\n')
