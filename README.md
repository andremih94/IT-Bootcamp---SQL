# IT-Bootcamp - SQL - Projekat

Ime i prezime kreatora: Andreja MIhailović

## Opis projekta: 

- Statistika klubova kroz SQL upite,
- Izveštaj o sezoni, analiza igre i zanimljivosti sa nastupa klubova u sezoni,
- Analiza lige, uporedjivanje sa pređašnim utakmicama, itd.
## Granularnost tabele
- U novokreiranoj tabeli fact_card jedan red u tabeli predstavlja jedan karton, tj. jedan dogadjaj iz utakmice u kome je neki igrac dobio zuti, drugi zuti ili crveni karton. Taj konkretan red ne sadrzi imena, vec kljuceve poput: event_id, match_id, date_key, team_id, player_id, referee_id i vrstu kartona. 
