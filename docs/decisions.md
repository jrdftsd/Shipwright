# Decisions

Write these in your own words. They double as interview prep.

## Template
**Date:**
**Decision:**
**Why:**
**What I gave up:**

---

Date: January 2, 2027

Decision: I had my agent set up the project on a local cloud before doing it on real AWS.

Why: This is to prevent mistakes that can lead to spending money.

What I gave up: Faster development. If I had started on real AWS, I would not have needed to set up and try the project on a local cloud first.



Date: January 2, 2027

Decision: Using the official image, where the Nginx main process runs as root.

Why: The official image is newer, and it has the latest bug fixes and security patches.

What I gave up: A rootless setup. If the Nginx main process were hacked, the hacker would have root privileges inside the container.
