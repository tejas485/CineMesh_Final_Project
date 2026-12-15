"""Create a local 100-record CineMesh demo movie catalogue.

Usage:
  python seed_demo_db.py          # create only when DB is missing/empty
  python seed_demo_db.py --reset  # replace existing demo DB (DESTRUCTIVE)
"""
import argparse
import sqlite3
from pathlib import Path
from config import Settings

TITLES = [
"Avatar", "The Matrix", "Blade Runner", "Blade Runner 2049", "Inception", "Interstellar", "Arrival", "Dune", "Dune: Part Two", "Star Wars: A New Hope",
"The Empire Strikes Back", "Return of the Jedi", "The Force Awakens", "Rogue One", "Guardians of the Galaxy", "The Fifth Element", "Alien", "Aliens", "Prometheus", "The Martian",
"Gravity", "Moon", "Ex Machina", "Her", "Minority Report", "Total Recall", "Terminator 2: Judgment Day", "The Terminator", "Edge of Tomorrow", "District 9",
"E.T. the Extra-Terrestrial", "Close Encounters of the Third Kind", "Jurassic Park", "The Lost World: Jurassic Park", "King Kong", "Godzilla", "Pacific Rim", "Transformers", "Spider-Man: Into the Spider-Verse", "The Avengers",
"Iron Man", "Black Panther", "Doctor Strange", "Captain America: The Winter Soldier", "Thor: Ragnarok", "The Dark Knight", "Batman Begins", "Joker", "V for Vendetta", "Watchmen",
"The Lord of the Rings: The Fellowship of the Ring", "The Two Towers", "The Return of the King", "The Hobbit: An Unexpected Journey", "Harry Potter and the Sorcerer's Stone", "Harry Potter and the Prisoner of Azkaban", "Fantastic Beasts and Where to Find Them", "The Chronicles of Narnia", "Pan's Labyrinth", "The Princess Bride",
"Pirates of the Caribbean: The Curse of the Black Pearl", "Indiana Jones and the Raiders of the Lost Ark", "The Mummy", "National Treasure", "The Goonies", "Jumanji", "The Jungle Book", "Life of Pi", "Cast Away", "The Secret Life of Walter Mitty",
"Forrest Gump", "The Shawshank Redemption", "The Green Mile", "Good Will Hunting", "A Beautiful Mind", "The Pursuit of Happyness", "The Intouchables", "Little Miss Sunshine", "The Truman Show", "Groundhog Day",
"Back to the Future", "Ghostbusters", "Home Alone", "The Grand Budapest Hotel", "Knives Out", "The Nice Guys", "Ocean's Eleven", "Catch Me If You Can", "The Social Network", "Moneyball",
"The Godfather", "Goodfellas", "Pulp Fiction", "Fight Club", "Se7en", "The Silence of the Lambs", "Shutter Island", "The Prestige", "Whiplash", "Parasite"
]
GENRES = ["Science Fiction, Adventure", "Science Fiction, Drama", "Action, Science Fiction", "Fantasy, Adventure", "Thriller, Mystery", "Drama", "Comedy, Drama", "Crime, Thriller", "Adventure, Family", "Action, Fantasy"]
STORIES = [
"A determined outsider discovers a hidden world and must decide where their loyalty belongs.",
"A team of unlikely allies faces a high-stakes mission that challenges their trust and courage.",
"In a changing city, a mysterious event reveals secrets that reshape the hero's understanding of reality.",
"A brilliant but troubled lead pursues the truth while consequences grow beyond their control.",
"A journey across unfamiliar territory becomes a test of identity, sacrifice, and hope.",
"An ordinary person is drawn into an extraordinary conflict between powerful opposing forces.",
"A carefully planned operation unravels, forcing the characters to improvise and confront their past.",
"A family or community must unite to overcome a threat and protect the future they share.",
"A strange discovery brings wonder at first, then danger as its true purpose becomes clear.",
"Two rivals are pushed into an uneasy alliance as a larger mystery comes to light."
]
TAGLINES = ["The future is closer than you think.", "Every choice changes the story.", "Some secrets refuse to stay buried.", "Beyond the unknown, a new beginning.", "One journey. Impossible odds.", "Reality is only the first mystery.", "Courage comes from unexpected places.", "The truth has a price.", "Nothing is quite what it seems.", "Together, they may change everything."]

def main():
    parser=argparse.ArgumentParser()
    parser.add_argument('--reset',action='store_true',help='replace the existing database (demo data only)')
    args=parser.parse_args()
    db=Path(Settings.DB_PATH)
    db.parent.mkdir(parents=True,exist_ok=True)
    if db.exists() and not args.reset:
        with sqlite3.connect(db) as c:
            try: count=c.execute('SELECT COUNT(*) FROM movies').fetchone()[0]
            except sqlite3.OperationalError: count=0
        if count >= 100:
            print(f'Database already has {count} movies; leaving it untouched: {db}')
            return
        print(f'Existing database has {count} movies; replacing it with 100 demo records. Use --reset to force replacement next time.')
    rows=[]
    for i,title in enumerate(TITLES,1):
        genre=GENRES[(i-1)%len(GENRES)]
        overview=STORIES[(i-1)%len(STORIES)] + f" This demo synopsis is associated with {title}, entry {i:03d}, and is placeholder content for local integration testing."
        tagline=TAGLINES[(i-1)%len(TAGLINES)]
        rows.append((100000+i,title,genre,overview,tagline,"",round(5.5+((i*7)%44)/10,1),80+((i*13)%110),1000000+i*937451,f"https://www.themoviedb.org/search?query={title.replace(' ','%20')}",'False'))
    with sqlite3.connect(db) as c:
        c.execute('DROP TABLE IF EXISTS movies')
        c.execute("CREATE TABLE movies(id INTEGER PRIMARY KEY,title TEXT NOT NULL,genres TEXT,overview TEXT,tagline TEXT,poster_path TEXT,vote_average REAL,runtime INTEGER,revenue INTEGER,homepage TEXT,adult TEXT DEFAULT 'False')")
        c.executemany('INSERT INTO movies VALUES(?,?,?,?,?,?,?,?,?,?,?)',rows)
        c.execute('CREATE INDEX idx_movies_title ON movies(title)')
        c.execute('CREATE INDEX idx_movies_genres ON movies(genres)')
        c.commit()
    print(f'Created {len(rows)} distinct demo movie entries in {db.resolve()}')
    print('Note: plot/tagline/rating fields are synthetic demo metadata, not verified film data.')

if __name__=='__main__': main()
