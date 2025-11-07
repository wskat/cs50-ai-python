import csv
import itertools
import sys

PROBS = {
    # Unconditional probabilities for having gene
    "gene": {
        2: 0.01,
        1: 0.03,
        0: 0.96
    },
    "trait": {
        # Probability of trait given two copies of gene
        2: {True: 0.65, False: 0.35},
        # Probability of trait given one copy of gene
        1: {True: 0.56, False: 0.44},
        # Probability of trait given no gene
        0: {True: 0.01, False: 0.99}
    },
    # Mutation probability
    "mutation": 0.01
}

def main():
    # Check for proper usage
    if len(sys.argv) != 2:
        sys.exit("Usage: python heredity.py data.csv")
    people = load_data(sys.argv[1])

    # Keep track of gene and trait probabilities for each person
    probabilities = {
        person: {
            "gene": {2: 0, 1: 0, 0: 0},
            "trait": {True: 0, False: 0}
        }
        for person in people
    }

    # Loop over all sets of people who might have the trait
    names = set(people)
    for have_trait in powerset(names):
        # Check if current set of people violates known information
        fails_evidence = any(
            (people[person]["trait"] is not None and
             people[person]["trait"] != (person in have_trait))
            for person in names
        )
        if fails_evidence:
            continue

        # Loop over all sets of people who might have the gene
        for one_gene in powerset(names):
            for two_genes in powerset(names - one_gene):
                # Update probabilities with new joint probability
                p = joint_probability(people, one_gene, two_genes, have_trait)
                update(probabilities, one_gene, two_genes, have_trait, p)

    # Ensure probabilities sum to 1
    normalize(probabilities)

    # Print results
    for person in people:
        print(f"{person}:")
        for field in probabilities[person]:
            print(f"  {field.capitalize()}:")
            for value in probabilities[person][field]:
                p = probabilities[person][field][value]
                print(f"    {value}: {p:.4f}")

def load_data(filename):
    """Load gene and trait data from a file into a dictionary."""
    data = dict()
    with open(filename) as f:
        reader = csv.DictReader(f)
        for row in reader:
            name = row["name"]
            data[name] = {
                "name": name,
                "mother": row["mother"] or None,
                "father": row["father"] or None,
                "trait": (True if row["trait"] == "1" else
                          False if row["trait"] == "0" else None)
            }
    return data

def powerset(s):
    """Return a list of all possible subsets of set s."""
    s = list(s)
    return [
        set(s) for s in itertools.chain.from_iterable(
            itertools.combinations(s, r) for r in range(len(s) + 1)
        )
    ]

def check_how_many_copies(person, one_gene, two_genes):
    if person in two_genes:
        return 2
    elif person in one_gene:
        return 1
    else:
        return 0

def probs_no_parents(copies_gene, has_trait):
    return PROBS["gene"][copies_gene] * PROBS["trait"][copies_gene][has_trait]

def probs_has_parents(person, people, one_gene, two_genes, has_trait):
    # Calculate probabilities based on parents
    mother = people[person]["mother"]
    father = people[person]["father"]

    if mother is None or father is None:
        return 0
    
    # Determine gene probabilities from parents
    inherits_from_mother = (mother in one_gene) * 1 + (mother in two_genes) * 2
    inherits_from_father = (father in one_gene) * 1 + (father in two_genes) * 2

    # Calculate probabilities
    if inherits_from_mother == 0 and inherits_from_father == 0:
        copies = 0
    elif inherits_from_mother == 2 or inherits_from_father == 2:
        copies = 2
    elif inherits_from_mother == 1 and inherits_from_father == 1:
        copies = 1
    else:
        copies = random.choices([0, 1, 2], weights=[0.25, 0.5, 0.25])[0]

    return probs_no_parents(copies, has_trait)

def joint_probability(people, one_gene, two_genes, have_trait):
    """Compute and return a joint probability."""
    probability = 1

    for person in people:
        copies_gene = check_how_many_copies(person, one_gene, two_genes)
        has_trait = person in have_trait

        if people[person]["mother"] is None and people[person]["father"] is None:
            probability *= probs_no_parents(copies_gene, has_trait)
        else:
            probability *= probs_has_parents(person, people, one_gene, two_genes, has_trait)
    
    return probability

def update(probabilities, one_gene, two_genes, have_trait, p):
    """Add to `probabilities` a new joint probability `p`."""
    for person in probabilities:
        copies = check_how_many_copies(person, one_gene, two_genes)
        has_trait = person in have_trait

        probabilities[person]["gene"][copies] += p
        probabilities[person]["trait"][has_trait] += p

def normalize(probabilities):
    """Update `probabilities` such that each probability distribution is normalized."""
    for person in probabilities:
        total_gene = sum(probabilities[person]["gene"].values())
        total_trait = sum(probabilities[person]["trait"].values())

        for copies in probabilities[person]["gene"]:
            probabilities[person]["gene"][copies] /= total_gene
        
        for trait in probabilities[person]["trait"]:
            probabilities[person]["trait"][trait] /= total_trait

if __name__ == "__main__":
    main()