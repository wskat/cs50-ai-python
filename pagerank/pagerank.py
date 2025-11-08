import os
import random
import re
import sys

DAMPING = 0.85
SAMPLES = 10000

def main():
    if len(sys.argv) != 2:
        sys.exit("Usage: python pagerank.py corpus")
    corpus = crawl(sys.argv[1])
    ranks = sample_pagerank(corpus, DAMPING, SAMPLES)
    print(f"PageRank Results from Sampling (n = {SAMPLES})")
    for page in sorted(ranks):
        print(f"  {page}: {ranks[page]:.4f}")

    ranks = iterate_pagerank(corpus, DAMPING)
    print(f"PageRank Results from Iteration")
    for page in sorted(ranks):
        print(f"  {page}: {ranks[page]:.4f}")

def crawl(directory):
    """Parse a directory of HTML pages and return a dictionary of pages and their links."""
    pages = dict()

    for filename in os.listdir(directory):
        if not filename.endswith(".html"):
            continue
        with open(os.path.join(directory, filename)) as f:
            contents = f.read()
            links = re.findall(r"<a\s+(?:[^>]*?)href=\"([^\"]*)\"", contents)
            pages[filename] = set(links) - {filename}

    for filename in pages:
        pages[filename] = set(
            link for link in pages[filename]
            if link in pages
        )

    return pages

def transition_model(corpus, page, damping_factor):
    """Return a probability distribution over which page to visit next."""
    probs = {}
    n = len(corpus)
    links = corpus[page]

    for key in corpus:
        if len(links) > 0:
            probs[key] = (1 - damping_factor) / n
            if key in links:
                probs[key] += damping_factor / len(links)
        else:
            probs[key] = 1 / n  # If no links, distribute evenly

    return probs

def sample_pagerank(corpus, damping_factor, n):
    """Return PageRank values for each page by sampling `n` pages."""
    pagerank = {page: 0 for page in corpus}
    page = random.choice(list(corpus.keys()))

    for _ in range(n):
        pagerank[page] += 1
        model = transition_model(corpus, page, damping_factor)
        page = random.choices(list(model.keys()), weights=model.values())[0]

    # Normalize PageRank values
    for page in pagerank:
        pagerank[page] /= n

    return pagerank

def iterate_pagerank(corpus, damping_factor):
    """Return PageRank values for each page by iteratively updating PageRank values."""
    pagerank = {page: 1 / len(corpus) for page in corpus}
    convergence_threshold = 0.001
    is_converged = False

    while not is_converged:
        new_pagerank = {}
        for page in pagerank:
            new_value = (1 - damping_factor) / len(corpus)

            for other_page in corpus:
                if page in corpus[other_page]:  # If other_page links to this page
                    new_value += damping_factor * (pagerank[other_page] / len(corpus[other_page]))

            new_pagerank[page] = new_value

        # Check for convergence
        is_converged = all(abs(new_pagerank[page] - pagerank[page]) < convergence_threshold for page in pagerank)
        pagerank = new_pagerank

    return pagerank

if __name__ == "__main__":
    main()