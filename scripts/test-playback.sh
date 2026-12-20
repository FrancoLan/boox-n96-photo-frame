#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
TEMP=$(mktemp -d)
trap 'rm -rf "$TEMP"' EXIT
cat > "$TEMP/TestPlayback.java" <<'JAVA'
package io.github.francolan.booxphotoframe;
import java.io.File;
import java.util.ArrayList;
import java.util.List;

public class TestPlayback {
    private static List<File> files(String names) {
        List<File> result = new ArrayList<File>();
        for (char name : names.toCharArray()) result.add(new File(String.valueOf(name)));
        return result;
    }

    private static void check(Playback p, String expected) {
        for (int i = 0; i < expected.length(); i++) {
            if (i > 0) p.move(1);
            if (!new File(expected.substring(i, i + 1)).equals(p.current())) {
                throw new AssertionError(expected + " at " + i + " got " + p.current());
            }
        }
    }

    public static void main(String[] args) {
        Playback p = new Playback();
        p.reset(files("ABCDEF"));
        check(p, "AB");
        List<File> download = files("ABCDEF");
        check(p, "BCD");
        p.refresh(download, files(""));
        check(p, "DEF");
        p.move(-1);
        p.refresh(files("ABCDEF"), files(""));
        check(p, "EF");
        p.refresh(files("ABCDEFX"), files("X"));
        p.refresh(files("ABCDEFX"), files(""));
        check(p, "XAB");
        p.refresh(files("ABCDEFXYZ"), files("YZ"));
        p.refresh(files("ABCDEFXYZ"), files(""));
        check(p, "YZCD");
        p.refresh(files("ABCEFXYZ"), files(""));
        check(p, "EF");
        p.refresh(files(""), files(""));
        p.move(1);
        if (p.current() != null) throw new AssertionError("Empty album");
        p.refresh(files("AB"), files("AB"));
        check(p, "ABAB");
        System.out.println("Playback checks passed.");
    }
}
JAVA
javac -source 7 -target 7 -Xlint:-options -d "$TEMP" "$ROOT/android/src/io/github/francolan/booxphotoframe/Playback.java" "$TEMP/TestPlayback.java"
java -cp "$TEMP" io.github.francolan.booxphotoframe.TestPlayback
