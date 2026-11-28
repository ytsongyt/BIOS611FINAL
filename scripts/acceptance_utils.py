"""Allocate an empty, isolated acceptance checkout without altering older copies."""
from pathlib import Path
from tempfile import mkdtemp

def new_acceptance_clone(root,head):
    parent=Path(root)/'_repro_check'
    parent.mkdir(exist_ok=True)
    return Path(mkdtemp(prefix='extension-'+head[:12]+'-',dir=parent))
