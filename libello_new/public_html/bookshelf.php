<?php
// bookshelf.php - Jalankan dengan: php -S localhost:8000
// Lalu buka browser: http://localhost:8000/bookshelf.php
?>
<!DOCTYPE html>
<html lang="id">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
<title>Bookshelf</title>
<style>
*{box-sizing:border-box;margin:0;padding:0}
body{background:#eee8d5;display:flex;justify-content:center;padding:24px;font-family:sans-serif;min-height:100vh}
.shelf-container{background:#e6dec6;border:3px solid #ccbd96;border-radius:10px;padding:14px;width:100%;max-width:820px}
.row-grid{display:grid;gap:14px;margin-bottom:14px}
.two-col{grid-template-columns:minmax(0,1fr) minmax(0,1fr)}
.shelf-surface{background:#d5c8a5;border-bottom:6px solid #a0835a;border-radius:4px 4px 0 0;display:flex;align-items:flex-end;padding:8px 10px 0;gap:3px;position:relative;min-width:0;max-width:100%;overflow-x:auto;overflow-y:hidden;-webkit-overflow-scrolling:touch;scrollbar-width:thin}
.book{display:flex;align-items:center;justify-content:center;border-radius:2px 2px 0 0;cursor:pointer;position:relative;transition:transform .18s cubic-bezier(.34,1.56,.64,1),box-shadow .18s;writing-mode:vertical-rl;text-orientation:mixed;transform:rotate(180deg);font-size:8px;font-weight:700;color:rgba(255,255,255,0.92);padding:5px 3px;letter-spacing:.3px;text-align:center;user-select:none;flex-shrink:0;line-height:1.2}
.book:hover{transform:rotate(180deg) translateY(10px);box-shadow:0 -8px 18px rgba(0,0,0,.25)}
.book.clicked{transform:rotate(180deg) translateY(-16px)!important;box-shadow:0 10px 28px rgba(0,0,0,.35)!important}
.b-pink{background:#e8b8c4}.b-purple{background:#cbb6c0}.b-red{background:#cc6d81}
.b-lavender{background:#d5c3cc}.b-rose{background:#e1a6b3}.b-mauve{background:#bca2ae}
.b-dustpink{background:#cbb6c0}.b-lilac{background:#c7b1bb}.b-coral{background:#d991a0}
.cup{width:26px;height:20px;border:2px solid #b29c71;border-radius:0 0 5px 5px;background:#efe9d7;flex-shrink:0;align-self:center;position:relative}
.cup::before{content:'';position:absolute;right:-7px;top:2px;width:6px;height:10px;border:2px solid #b29c71;border-radius:0 6px 6px 0}
.plant-wrap{display:flex;align-items:flex-end;justify-content:center;flex-shrink:0}
/* Modal */
.modal-overlay{position:fixed;inset:0;background:rgba(0,0,0,.48);display:flex;align-items:center;justify-content:center;z-index:200;opacity:0;pointer-events:none;transition:opacity .2s}
.modal-overlay.show{opacity:1;pointer-events:all}
.modal-box{background:#f7f3e7;border-radius:14px;padding:30px 34px;max-width:320px;width:90%;text-align:center;transform:scale(.82) translateY(22px);transition:transform .22s cubic-bezier(.34,1.56,.64,1)}
.modal-overlay.show .modal-box{transform:scale(1) translateY(0)}
.modal-cover{width:72px;height:104px;border-radius:5px;margin:0 auto 14px;display:flex;align-items:center;justify-content:center;color:#ffffff;font-size:10px;font-weight:700;text-align:center;padding:7px;line-height:1.3}
.modal-title{font-size:18px;font-weight:700;color:#361323;margin-bottom:8px}
.modal-desc{font-size:13px;color:#6f374e;line-height:1.55;margin-bottom:18px}
.modal-close{background:#cc6d81;color:#ffffff;border:none;border-radius:7px;padding:9px 24px;cursor:pointer;font-size:13px;font-weight:700}
.modal-close:hover{background:#af3852}
.shelf-container{min-width:0}
.row-grid>*,.row-flex>*{min-width:0}
@media(max-width:700px){.row-flex{flex-direction:column}.row-flex>div[style*="align-items:flex-end"]{justify-content:center;padding-bottom:0!important}body{padding:12px}.shelf-container{padding:10px}.two-col{grid-template-columns:minmax(0,1fr)}}
@media(max-width:420px){.modal-box{padding:22px 18px}}
</style>
</head>
<body>

<?php
$books = [
  ["The Girl with the Dragon Tattoo","Stieg Larsson's crime thriller about a journalist and a hacker investigating the disappearance of a wealthy woman.","b-dustpink",22,96],
  ["Anne Frank: The Diary","The diary of Anne Frank, a Jewish girl hiding from the Nazis in Amsterdam during World War II.","b-lilac",20,90],
  ["The Alchemist","Paulo Coelho's novel about a young shepherd's journey to follow his dream to the Egyptian pyramids.","b-pink",18,85],
  ["Becoming","Michelle Obama's memoir of her journey from Chicago's South Side to the White House.","b-purple",19,92],
  ["Animal Farm","George Orwell's political allegory about a group of animals who rebel against their master.","b-red",22,88],
  ["East of Eden","John Steinbeck's family epic exploring themes of evil, morality, and redemption.","b-lavender",22,93],
  ["Freedom","Jonathan Franzen's novel about a modern American family and the choices that shape a life.","b-rose",22,86],
  ["Educated","Tara Westover's memoir of growing up isolated and fighting hard to get a formal education.","b-mauve",22,91],
  ["Steve Jobs","The authorized biography of Steve Jobs by Walter Isaacson — the Apple founder who revolutionized technology.","b-pink",22,87],
];
$books2 = [
  ["1984","George Orwell's dystopian novel about a totalitarian society watched over by Big Brother.","b-dustpink",22,85],
  ["Thinking, Fast and Slow","Daniel Kahneman's psychology book on the two systems of thinking behind human decision-making.","b-lilac",22,90],
  ["Sapiens","A brief history of humankind by Yuval Noah Harari, from the Stone Age to the modern era.","b-purple",22,95],
  ["The Great Gatsby","F. Scott Fitzgerald's classic novel about the American Dream and opulence in the 1920s Jazz Age.","b-red",22,88],
  ["The Hunger Games","Suzanne Collins's dystopian novel about Katniss Everdeen fighting to survive.","b-lavender",22,92],
  ["Of Mice and Men","John Steinbeck's novella about two migrant workers who dream of owning their own land.","b-rose",22,86],
  ["Lord of the Flies","William Golding's novel about a group of boys stranded on an uninhabited island.","b-pink",22,91],
  ["Fahrenheit 451","Ray Bradbury's novel about a future society where books are burned by the government.","b-mauve",22,87],
];
$books3 = [
  ["The Fall","Albert Camus's philosophical novel about the confession of a successful yet alienated Parisian lawyer.","b-pink",22,76],
  ["White Nights","Fyodor Dostoevsky's novella about loneliness and unrequited love in Petersburg.","b-purple",22,80],
  ["The Stranger","Albert Camus's existentialist novel about Meursault, who is indifferent to social norms.","b-red",22,74],
  ["The Picture of Dorian Gray","Oscar Wilde's novel about a handsome man who stays young while his portrait ages and decays.","b-lavender",22,78],
  ["Fahrenheit 451","Ray Bradbury's novel — a fireman who burns books discovers the power of literature.","b-mauve",22,72],
];
$books4 = [
  ["No Longer Human","Osamu Dazai's novel about a man who feels completely estranged from humanity.","b-dustpink",20,86],
  ["The Master and Margarita","Mikhail Bulgakov's satirical novel about the devil's visit to Soviet-era Moscow.","b-lilac",20,82],
  ["The Gambler","Fyodor Dostoevsky's novel about gambling addiction and destructive obsession.","b-pink",20,88],
  ["The Nose","Nikolai Gogol's satirical story about a clerk whose nose suddenly vanishes and starts living on its own.","b-purple",20,84],
  ["The Girl with the Dragon Tattoo","Stieg Larsson's thriller about a murder mystery inside a Swedish industrialist family.","b-red",20,80],
  ["The Giver","Lois Lowry's novel about a seemingly perfect society hiding a dark secret.","b-lavender",20,86],
  ["Eat, Pray, Love","Elizabeth Gilbert's memoir of finding herself through Italy, India, and Bali.","b-rose",20,82],
  ["Life of Pi","Yann Martel's novel about an Indian boy who survives at sea with a Bengal tiger.","b-mauve",20,87],
  ["The Trial","Franz Kafka's novel about Josef K., put on trial without ever being told why.","b-pink",20,83],
];
$books5 = [
  ["Becoming","Michelle Obama's memoir.","b-purple",20,86],
  ["Steve Jobs","Biography of Steve Jobs.","b-red",20,82],
  ["Educated","Tara Westover's memoir.","b-lavender",20,88],
  ["Freedom","Jonathan Franzen's novel.","b-rose",20,84],
  ["East of Eden","John Steinbeck's epic.","b-dustpink",20,80],
  ["The Alchemist","Paulo Coelho's novel.","b-pink",20,86],
  ["The Help","Kathryn Stockett's novel about Black women in 1960s Mississippi.","b-purple",20,82],
  ["1984","George Orwell's dystopian novel.","b-red",20,87],
  ["Thinking, Fast and Slow","Daniel Kahneman's psychology book.","b-lavender",20,83],
];
$books6 = [
  ["Anne Frank: The Diary","b-dustpink",20,76,"Anne Frank's diary from hiding from the Nazis in Amsterdam."],
  ["The Alchemist","b-lilac",20,72,"Paulo Coelho's novel about a shepherd boy chasing his dream to the Egyptian pyramids."],
  ["Becoming","b-pink",20,78,"Michelle Obama's memoir."],
  ["Steve Jobs","b-purple",20,74,"Steve Jobs's biography by Walter Isaacson."],
  ["Educated","b-red",20,70,"Tara Westover's memoir about her struggle for an education."],
  ["Freedom","b-lavender",20,76,"Jonathan Franzen's novel."],
  ["East of Eden","b-rose",20,72,"John Steinbeck's family epic."],
  ["Animal Farm","b-mauve",20,78,"George Orwell's political allegory."],
  ["Steve Jobs","b-pink",20,74,"Biography of Steve Jobs."],
  ["Sapiens","b-purple",20,80,"Yuval Noah Harari's history of humankind."],
  ["The Great Gatsby","b-red",20,75,"F. Scott Fitzgerald's novel."],
  ["The Hunger Games","b-lavender",20,71,"Suzanne Collins's dystopian novel."],
  ["Of Mice and Men","b-rose",20,77,"John Steinbeck's novella about friendship."],
  ["Lord of the Flies","b-dustpink",20,73,"William Golding's novel."],
  ["Fahrenheit 451","b-pink",20,79,"Ray Bradbury's novel."],
  ["The Picture of Dorian Gray","b-purple",20,75,"Oscar Wilde's novel about eternal beauty."],
  ["The Stranger","b-red",20,71,"Albert Camus's novel."],
  ["Sapiens","b-lavender",20,77,"A brief history of humankind."],
];

function renderBook($b, $idx) {
  $title = htmlspecialchars($b[0]);
  $desc  = htmlspecialchars($b[1]);
  $cls   = $b[2];
  $w     = $b[3];
  $h     = $b[4];
  echo "<div class=\"book $cls\" style=\"width:{$w}px;height:{$h}px\" data-title=\"$title\" data-desc=\"$desc\">$title</div>\n";
}
?>

<div class="shelf-container">

  <!-- Row 1: two columns -->
  <div class="row-grid two-col">
    <div>
      <div class="shelf-surface" style="min-height:105px">
        <?php foreach($books as $i=>$b) renderBook($b,$i); ?>
      </div>
    </div>
    <div>
      <div class="shelf-surface" style="min-height:105px">
        <?php foreach($books2 as $i=>$b) renderBook($b,$i); ?>
        <div class="cup"></div>
      </div>
    </div>
  </div>

  <!-- Row 2: No Longer Human etc + second shelf -->
  <div class="row-grid two-col">
    <div>
      <div class="shelf-surface" style="min-height:88px">
        <?php
        $r2a=[
          ["No Longer Human","Osamu Dazai's novel about alienation from humanity.","b-pink",22,80],
          ["The Fall","Albert Camus's novel about a lawyer's confession.","b-purple",22,76],
          ["White Nights","Dostoevsky's novella about loneliness and unrequited love.","b-red",22,82],
          ["The Stranger","Albert Camus's novel about existentialism.","b-lavender",22,78],
          ["The Master and Margarita","Bulgakov's satirical novel.","b-mauve",22,84],
        ];
        foreach($r2a as $b) renderBook($b,0);
        ?>
      </div>
    </div>
    <div>
      <div class="shelf-surface" style="min-height:88px">
        <?php
        $r2b=[
          ["The Help","Kathryn Stockett's novel about domestic workers in 1960s Mississippi.","b-dustpink",22,82],
          ["1984","George Orwell's dystopian novel.","b-pink",22,78],
          ["Thinking, Fast and Slow","Daniel Kahneman's psychology book.","b-purple",22,85],
          ["Sapiens","Harari's history of humankind.","b-red",22,79],
          ["The Great Gatsby","F. Scott Fitzgerald's novel.","b-lavender",22,83],
          ["The Hunger Games","Suzanne Collins's dystopian novel.","b-rose",22,77],
          ["Of Mice and Men","John Steinbeck's novella.","b-mauve",22,81],
          ["Lord of the Flies","William Golding's novel.","b-pink",22,76],
        ];
        foreach($r2b as $b) renderBook($b,0);
        ?>
      </div>
    </div>
  </div>

  <!-- Row 3: with plant left + two shelves -->
  <div class="row-grid two-col">
    <div>
      <div class="shelf-surface" style="min-height:90px;position:relative">
        <div class="plant-wrap" style="margin-right:4px">
          <svg width="44" height="64" viewBox="0 0 44 64"><ellipse cx="22" cy="56" rx="15" ry="6" fill="#c7ae6f"/><rect x="18" y="34" width="8" height="24" fill="#9b7d55"/><ellipse cx="22" cy="32" rx="14" ry="10" fill="#8d9578"/><ellipse cx="13" cy="24" rx="10" ry="7" fill="#71795b"/><ellipse cx="31" cy="22" rx="10" ry="7" fill="#848c6f"/><ellipse cx="22" cy="18" rx="10" ry="8" fill="#979f82"/></svg>
        </div>
        <?php foreach($books3 as $b) renderBook($b,0); ?>
      </div>
    </div>
    <div>
      <div class="shelf-surface" style="min-height:90px">
        <?php
        $r3b=[
          ["The Gambler","Dostoevsky's novel about gambling addiction.","b-pink",20,78],
          ["The Nose","Gogol's satire about a missing nose.","b-purple",20,74],
          ["The Trial","Kafka's novel about an absurd trial.","b-red",20,80],
          ["Life of Pi","Yann Martel's novel about an adventure at sea.","b-lavender",20,76],
          ["The Alchemist","Paulo Coelho's novel.","b-rose",20,72],
          ["Anne Frank: The Diary","Anne Frank's diary.","b-mauve",20,77],
          ["The Girl with the Dragon Tattoo","Stieg Larsson's thriller.","b-pink",20,73],
          ["The Giver","Lois Lowry's novel about a dystopian society.","b-purple",20,79],
          ["Eat, Pray, Love","Elizabeth Gilbert's memoir.","b-red",20,75],
        ];
        foreach($r3b as $b) renderBook($b,0);
        ?>
      </div>
    </div>
  </div>

  <!-- Row 4: long shelf with big plant in middle -->
  <div class="row-flex" style="display:flex;gap:10px;margin-bottom:14px">
    <div style="flex:1">
      <div class="shelf-surface" style="min-height:95px">
        <?php foreach($books4 as $b) renderBook($b,0); ?>
      </div>
    </div>
    <div style="display:flex;align-items:flex-end;padding-bottom:6px">
      <svg width="68" height="112" viewBox="0 0 68 112">
        <ellipse cx="34" cy="102" rx="27" ry="8" fill="#a48a60"/>
        <rect x="27" y="70" width="14" height="36" rx="2" fill="#91724c"/>
        <rect x="9" y="64" width="50" height="13" rx="3" fill="#ae966b"/>
        <rect x="11" y="50" width="46" height="16" rx="3" fill="#91724c"/>
        <rect x="7" y="37" width="54" height="15" rx="3" fill="#ae966b"/>
        <ellipse cx="34" cy="37" rx="23" ry="8" fill="#ae966b"/>
        <ellipse cx="20" cy="24" rx="14" ry="10" fill="#6d7557"/>
        <ellipse cx="48" cy="22" rx="14" ry="10" fill="#7b8365"/>
        <ellipse cx="34" cy="14" rx="18" ry="12" fill="#8b9376"/>
        <ellipse cx="27" cy="7" rx="10" ry="8" fill="#99a184"/>
        <ellipse cx="41" cy="5" rx="10" ry="8" fill="#80886b"/>
      </svg>
    </div>
    <div style="flex:1">
      <div class="shelf-surface" style="min-height:95px">
        <?php foreach($books5 as $b) renderBook($b,0); ?>
      </div>
    </div>
  </div>

  <!-- Row 5: bottom full-width shelf -->
  <div>
    <div class="shelf-surface" style="min-height:85px">
      <?php
      foreach($books6 as $b){
        $title=htmlspecialchars($b[0]);
        $cls=$b[1]; $w=$b[2]; $h=$b[3];
        $desc=htmlspecialchars($b[4]);
        echo "<div class=\"book $cls\" style=\"width:{$w}px;height:{$h}px\" data-title=\"$title\" data-desc=\"$desc\">$title</div>\n";
      }
      ?>
    </div>
  </div>

</div>

<!-- Modal -->
<div class="modal-overlay" id="modal">
  <div class="modal-box">
    <div class="modal-cover" id="modal-cover"></div>
    <div class="modal-title" id="modal-title"></div>
    <div class="modal-desc" id="modal-desc"></div>
    <button class="modal-close" onclick="closeModal()">&#x2715; Close</button>
  </div>
</div>

<script>
var active=null;
document.querySelectorAll('.book').forEach(function(b){
  b.addEventListener('click',function(e){
    e.stopPropagation();
    if(active&&active!==this){active.classList.remove('clicked');}
    this.classList.toggle('clicked');
    active=this.classList.contains('clicked')?this:null;
    if(active){
      var bg=window.getComputedStyle(this).backgroundColor;
      document.getElementById('modal-title').textContent=this.dataset.title;
      document.getElementById('modal-desc').textContent=this.dataset.desc;
      var mc=document.getElementById('modal-cover');
      mc.style.background=bg;
      mc.textContent=this.dataset.title;
      document.getElementById('modal').classList.add('show');
    }
  });
});
function closeModal(){
  document.getElementById('modal').classList.remove('show');
  if(active){active.classList.remove('clicked');active=null;}
}
document.getElementById('modal').addEventListener('click',function(e){
  if(e.target===this)closeModal();
});
document.addEventListener('keydown',function(e){if(e.key==='Escape')closeModal();});
</script>
</body>
</html>