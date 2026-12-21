package io.github.francolan.booxphotoframe;

import java.io.File;
import java.util.ArrayList;
import java.util.List;

// Owned by the UI thread. Background downloads never snapshot or restore the cursor.
final class Playback {
    private final ArrayList<File> normal = new ArrayList<File>();
    private final ArrayList<File> priority = new ArrayList<File>();
    private File current;
    private File resume;

    File current() { return current; }

    void reset(List<File> files) {
        normal.clear();
        normal.addAll(files);
        priority.clear();
        resume = null;
        current = files.isEmpty() ? null : files.get(0);
    }

    void refresh(List<File> files, List<File> added) {
        if (files.isEmpty()) {
            reset(files);
            return;
        }
        // Remember the successor in the old order before inserting any new files.
        if (priority.isEmpty()) resume = successor(current, files);
        else if (!files.contains(resume)) resume = successor(resume, files);
        normal.clear();
        normal.addAll(files);
        priority.retainAll(files);
        for (File file : added) {
            if (normal.contains(file) && !priority.contains(file) && !file.equals(current)) {
                priority.add(file);
            }
        }
        if (!priority.isEmpty()) {
            if (!priority.contains(current)) current = priority.get(0);
        } else if (!normal.contains(current)) {
            current = resume;
        }
    }

    private File successor(File anchor, List<File> available) {
        int index = normal.indexOf(anchor);
        for (int offset = 1; offset <= normal.size(); offset++) {
            File candidate = normal.get((index + offset) % normal.size());
            if (available.contains(candidate)) return candidate;
        }
        return available.get(0);
    }

    void move(int delta) {
        if (normal.isEmpty()) return;
        List<File> list = priority.isEmpty() ? normal : priority;
        int index = list.indexOf(current);
        if (!priority.isEmpty() && delta > 0 && index == priority.size() - 1) {
            priority.clear();
            if (!current.equals(resume)) {
                current = resume;
                return;
            }
            list = normal;
            index = normal.indexOf(current);
        }
        current = list.get((index + delta + list.size()) % list.size());
    }
}
