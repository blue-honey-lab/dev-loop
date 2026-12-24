import sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent.parent / "src"))
from hello import greet

def test_greet():
    assert greet("world") == "Hello, world!"


def test_farewell():
    from hello import farewell
    assert farewell("world") == "Goodbye, world!"
