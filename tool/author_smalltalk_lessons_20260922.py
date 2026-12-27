"""Rebuild the authored Small Talk catalog; no network, randomness or source writes.

Each editorial row fixes a semantic group, title and scene/communicative goal.
The first ID is the scene's answer; IDs are never assigned by array chunking.
Meaning questions reuse source translations, with explicit semantic exclusions.
Run --check to validate the checked-in catalog against its authored definition.
"""
from __future__ import annotations
import argparse
import collections
import difflib
import hashlib
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / 'assets/data/smalltalk.json'
DEST = ROOT / 'assets/data/smalltalk_lessons.json'
CAP = dict(a1=6, a2=6, b1=5, b2=5, c1=4, c2=4)

def tri(text):
    parts = text.split('~')
    assert len(parts) == 3, text
    return dict(zip(('ko', 'de', 'en'), parts))

# level | topic | stable semantic slug | source number list | KO~DE~EN title | KO~DE~EN scene
ROWS = '''
a1|weather|outside|1,2,14|밖의 날씨~Das Wetter draußen~The weather outside|밖에 나왔어요. 날씨가 좋아서 그 느낌으로 대화를 시작해요.~Du gehst nach draußen. Das Wetter ist schön, und du sprichst die andere Person darauf an.~You step outside and start a conversation by commenting on the pleasant weather.
a1|mood|today|3,15|지금 기분~Wie es gerade geht~How you feel now|오늘 기분이 좋아요. 그 기분을 말해요.~Du bist heute gut gelaunt und möchtest das sagen.~You are in a good mood today and want to say so.
a1|weekend|plans|4,16|주말 이야기~Über das Wochenende sprechen~Talking about the weekend|주말에 보통 무엇을 하는지 궁금해요.~Du möchtest wissen, was die andere Person normalerweise am Wochenende macht.~You want to know what the other person does on weekends.
a1|food|meal|5,17,63,64,82|함께 먹기~Gemeinsam essen~Eating together|음식을 먹었어요. 정말 맛있다고 말해요.~Du probierst das Essen und findest es wirklich lecker.~You taste the food and want to say it is really delicious.
a1|daily|routine|6,18,81|하루의 일상~Alltag zu Hause~Everyday routines|커피 이야기를 해요. 상대가 커피를 마셨는지 물어봐요.~Ihr sprecht über Kaffee. Du fragst, ob die andere Person Kaffee getrunken hat.~You are talking about coffee and ask whether the other person has had any.
a1|daily|turn|90|내 차례~Wann bin ich dran?~Waiting your turn|순서를 기다리고 있어요. 내 차례가 언제인지 물어봐요.~Du wartest und möchtest wissen, wann du an der Reihe bist.~You are waiting and want to know when your turn is.
a1|screen|taste|7,19|영화와 드라마~Filme und Serien~Films and dramas|같은 드라마 이야기를 해요. 그 드라마가 재미있다고 말해요.~Ihr sprecht über eine Serie. Du findest sie unterhaltsam.~You are discussing a drama and want to say it is entertaining.
a1|music|song|8,20|좋아하는 노래~Ein Lied mögen~Liking a song|지금 듣는 노래가 정말 좋아요. 그 느낌을 말해요.~Das Lied, das gerade läuft, gefällt dir sehr.~You really like the song that is playing and want to say so.
a1|hobby|drawing|9,21|취미 묻기~Nach Hobbys fragen~Asking about hobbies|상대의 취미를 알고 싶어요.~Du möchtest das Hobby der anderen Person kennenlernen.~You want to find out what the other person's hobby is.
a1|travel|preferences|10,22|좋아하는 여행~Reiselust~Enjoying travel|여행 이야기가 나왔어요. 여행을 아주 좋아한다고 말해요.~Ihr sprecht über Reisen. Du reist selbst sehr gern.~Travel comes up in conversation. You want to say you really enjoy traveling.
a1|travel|outing|59,60,61,62|여행지에서 부탁하기~Unterwegs um Hilfe bitten~Asking for help on a trip|사진에 함께 나오고 싶어요. 다른 사람에게 사진을 찍어 달라고 부탁해요.~Du möchtest mit aufs Foto und bittest jemanden, es aufzunehmen.~You want to be in the photo and ask someone to take it for you.
a1|work_study|busy|11,23|바쁜 하루~Ein voller Tag~A busy day|상대에게 일이 많은지 물어봐요.~Du fragst, ob die andere Person viel Arbeit hat.~You ask whether the other person has a lot of work.
a1|family|checkin|12,24|가족 안부~Nach der Familie fragen~Asking about family|상대의 가족이 많은지 궁금해요.~Du möchtest wissen, ob die andere Person eine große Familie hat.~You want to know whether the other person has a large family.
a1|health|rest|13,25|운동과 휴식~Bewegung und Erholung~Exercise and rest|운동 이야기를 시작해요. 상대가 운동을 좋아하는지 물어봐요.~Du beginnst ein Gespräch über Sport und fragst, ob die andere Person Sport mag.~You start talking about exercise and ask whether the other person enjoys it.
a1|kpop|interest|26,27|케이팝 좋아하기~K-Pop mögen~Liking K-pop|케이팝을 정말 좋아한다고 말해요.~Du möchtest sagen, dass du K-Pop sehr magst.~You want to say that you really like K-pop.
a1|dating|relationship|28,29|만나는 사람~Über Beziehungen sprechen~Talking about relationships|이미 연애 이야기를 하고 있어요. 남자친구가 있는지 물어봐요.~Ihr sprecht bereits über Beziehungen. Du fragst nach einem festen Freund.~You are already talking about relationships and ask whether the other person has a boyfriend.
a1|interview|nerves|30,31|면접 전 긴장~Nervos vor dem Gespräch~Interview nerves|면접을 앞두고 있어요. 정말 떨린다고 말해요.~Vor dem Vorstellungsgespräch bist du sehr aufgeregt.~Before the interview, you want to say you are really nervous.
a1|job_hunting|preparation|32,33|취업 준비~Bewerbungen vorbereiten~Preparing job applications|요즘 무엇을 하는지 물어봤어요. 취업을 준비 중이라고 답해요.~Du wirst gefragt, was du gerade machst. Du bereitest dich auf Bewerbungen vor.~Someone asks what you are doing these days. You are preparing to find a job.
a1|moving|newhome|34,35|새집 소식~Neu umgezogen~News of a move|최근에 이사했어요. 그 소식을 말해요.~Du bist vor Kurzem umgezogen und erzählst davon.~You moved recently and want to share the news.
a1|hospital|visit|36,37,86|병원과 약국~Arztpraxis und Apotheke~Clinic and pharmacy|오늘 병원에 다녀올 생각이에요. 그 계획을 말해요.~Du hast vor, heute noch zum Arzt zu gehen.~You are planning to go to the clinic today and want to say so.
a1|transport|taxi|38,39,43|택시에서~Im Taxi~In a taxi|택시에 탔어요. 목적지는 경복궁이에요.~Du sitzt im Taxi und möchtest zum Gyeongbokgung-Palast.~You are in a taxi and want to go to Gyeongbokgung Palace.
a1|transport|public|40,41,42,85,87|버스와 지하철~Bus und U-Bahn~Bus and subway|버스를 타기 전에 명동에 가는 버스인지 물어봐요.~Vor dem Einsteigen fragst du, ob der Bus nach Myeongdong fährt.~Before boarding, you ask whether the bus goes to Myeongdong.
a1|shopping|choose|44,45,46,47,48|물건 고르기~Etwas aussuchen~Choosing what to buy|여러 물건을 골랐어요. 모두 합쳐 얼마인지 물어봐요.~Du hast mehrere Dinge ausgesucht und fragst nach dem Gesamtpreis.~You have picked several items and ask for the total price.
a1|shopping|service|49,83,84,88|가게와 주문 정보~Informationen zur Bestellung~Shop and order details|나중에 다시 오려고 해요. 가게가 문을 닫는 시간을 물어봐요.~Du möchtest später wiederkommen und fragst nach der Schließzeit.~You plan to return later and ask when the shop closes.
a1|phone|call|50,51,52,53|전화 받기~Ans Telefon gehen~Answering the phone|전화가 왔어요. 전화를 받으며 첫마디를 해요.~Das Telefon klingelt. Du meldest dich am Telefon.~The phone rings. You answer with the usual opening greeting.
a1|phone|card|89|교통카드 충전 장소 묻기~Nach einer Aufladestelle fragen~Asking where to top up|교통카드를 충전할 곳을 물어봐요.~Du möchtest wissen, wo du deine Verkehrskarte aufladen kannst.~You ask where you can top up your transport card.
a1|emergency|help|54,55,56,57,58|도움 요청과 분실~Hilfe und verlorene Sachen~Help and lost belongings|급히 다른 사람의 도움이 필요해요. 먼저 도와 달라고 말해요.~Du brauchst dringend Unterstützung und rufst nach Hilfe.~You urgently need assistance and call for help.
a1|partner_family|arrival|65,66,67,68,69,70|가족 집 첫 방문~Der erste Familienbesuch~First visit to the family home|처음 방문한 집에서 상대를 어머님이라고 불러도 되는지 확인해요.~Beim ersten Besuch fragst du, ob du die Anrede 어머님 verwenden darfst.~On a first visit, you ask whether it is all right to use the address 어머님.
a1|partner_family|holiday|71,72,73,74,75,76|식사와 명절 준비~Essen und Festvorbereitungen~Meals and holiday preparations|아버님께 진지를 드셨는지 여쭤봐요.~Du sprichst den Vater mit 아버님 an und fragst respektvoll, ob er gegessen hat.~Addressing the father as 아버님, you respectfully ask whether he has eaten.
a1|partner_family|photos|77,78,79,80|호칭과 사진~Anreden und Fotos~Names and photos|현우의 남동생을 어떻게 불러야 할지 몰라서 물어봐요.~Du bist unsicher, wie du Hyunwoos jüngeren Bruder ansprechen sollst.~You are unsure how to address Hyunwoo's younger brother and ask.
a1|theme_park_date|rides|91,92,93,94|놀이기구 고르기~Eine Attraktion auswählen~Choosing a ride|함께 탈 놀이기구를 가리키며 타 볼지 물어봐요.~Du zeigst auf eine Attraktion und schlägst vor, gemeinsam damit zu fahren.~You point to a ride and suggest going on it together.
a1|theme_park_date|break|95,96,97,98|앉아서 간식 먹기~Sitzen und etwas essen~Sitting down for a snack|빈자리가 보여요. 그곳에 앉자고 제안해요.~Du entdeckst freie Plätze und schlägst vor, sich dort hinzusetzen.~You spot some empty seats and suggest sitting there.
a1|theme_park_date|memory|99,100|사진과 하루의 소감~Fotos und Tagesrückblick~Photos and the day's memories|사진 찍기 좋은 곳이에요. 여기서 함께 사진을 찍자고 해요.~Hier ist ein guter Fotoplatz. Du schlägst ein gemeinsames Foto vor.~This is a good spot for a photo. You suggest taking one together here.
a2|weather|weekend|1,13|주말 날씨 준비~Fürs Wochenendwetter planen~Planning for weekend weather|주말 날씨가 좋을지 궁금해서 물어봐요.~Du fragst, ob am Wochenende wohl schönes Wetter sein wird.~You ask whether the weather will be nice this weekend.
a2|mood|condition|2,14|요즘 컨디션~Wie es in letzter Zeit geht~How you have been feeling|요즘 계속 조금 피곤해요. 내 상태를 말해요.~Du bist in letzter Zeit etwas müde und erzählst davon.~You have been a bit tired lately and want to say so.
a2|weekend|arrange|3,15,74,76,77|주말 약속 잡기~Sich fürs Wochenende verabreden~Making weekend plans|이번 주말에 함께 산책하자고 제안해요.~Du schlägst einen gemeinsamen Spaziergang dieses Wochenende vor.~You suggest going for a walk together this weekend.
a2|food|preferences|4,16,56,57|함께 먹을 음식~Gemeinsam Essen auswählen~Choosing a meal together|점심을 함께 먹고 싶어서 초대해요.~Du lädst die andere Person zum gemeinsamen Mittagessen ein.~You invite the other person to have lunch together.
a2|daily|morning|5,17|아침과 시간~Der Morgen und die Zeit~Mornings and timing|오늘 아침 일찍 일어났다는 이야기를 해요.~Du erzählst, dass du heute Morgen früh aufgestanden bist.~You say that you got up early this morning.
a2|screen|watching|6,18|요즘 보는 작품~Was du gerade schaust~What you are watching|상대가 요즘 어떤 드라마를 보는지 물어봐요.~Du fragst, welche Serie die andere Person gerade schaut.~You ask which drama the other person is watching these days.
a2|music|preferences|7,19|음악 취향과 공연~Musikgeschmack und Konzerte~Music tastes and concerts|좋아하는 음악이 무엇인지 물어봐요.~Du fragst nach dem Musikgeschmack.~You ask what kind of music the other person likes.
a2|hobby|freetime|8,20|여가와 새로운 취미~Freizeit und neue Hobbys~Free time and new hobbies|시간이 날 때 보통 무엇을 하는지 궁금해요.~Du möchtest wissen, was die andere Person normalerweise in ihrer Freizeit macht.~You want to know what the other person usually does in their free time.
a2|travel|pastfuture|9,21|가고 싶은 곳과 다녀온 곳~Reiseziele und Urlaubserinnerungen~Travel wishes and past trips|다음에 여행하고 싶은 곳이 어디인지 물어봐요.~Du fragst, wohin die andere Person gern reisen würde.~You ask where the other person would like to travel.
a2|work_study|activity|10,22|하는 일과 함께 공부하기~Arbeit und gemeinsames Lernen~Work and studying together|상대가 요즘 무슨 일을 하는지 물어봐요.~Du fragst, was die andere Person gerade beruflich macht.~You ask what kind of work the other person does these days.
a2|family|time|11,23|가족과 보내는 시간~Zeit mit der Familie~Time with family|주말에 가족과 무엇을 하는지 물어봐요.~Du fragst nach gemeinsamen Wochenendaktivitäten mit der Familie.~You ask what the other person does with family on weekends.
a2|health|habits|12,24,75|운동과 휴식 습관~Sport und Erholung im Alltag~Exercise and rest habits|평소에 어떤 운동을 하는지 물어봐요.~Du fragst, welchen Sport die andere Person normalerweise macht.~You ask what kind of exercise the other person usually does.
a2|kpop|fan|25,26|좋아하는 아이돌과 공연~Idols und Konzerte~Idols and concerts|상대가 좋아하는 아이돌이 누구인지 물어봐요.~Du fragst nach dem Lieblingsidol der anderen Person.~You ask which idol the other person likes.
a2|dating|experience|27,28|취향과 만남 경험~Vorlieben und Dating-Erfahrungen~Preferences and dating experiences|어떤 사람에게 끌리는지 물어봐요.~Du fragst, auf welchen Typ Mensch die andere Person steht.~You ask what type of person the other person likes.
a2|interview|application|29,30|면접 일정과 지원처~Termin und Bewerbung~Interview timing and applications|면접이 잡혔다는 말을 듣고 날짜를 물어봐요.~Du hörst von einem anstehenden Vorstellungsgespräch und fragst nach dem Termin.~You hear about an upcoming interview and ask when it is.
a2|job_hunting|applications|31,32|희망 회사와 지원서~Wunschunternehmen und Bewerbung~Preferred companies and applications|어떤 회사에 취업하고 싶은지 물어봐요.~Du fragst, bei welcher Art von Unternehmen die andere Person arbeiten möchte.~You ask what kind of company the other person wants to work for.
a2|moving|logistics|33,34,82,83|집 보기와 이사 일정~Besichtigung und Umzugstermin~Viewing a home and moving dates|이사할 계획을 듣고 어디로 가는지 물어봐요.~Du hörst von einem geplanten Umzug und fragst nach dem Ziel.~You hear about plans to move and ask where the person is moving to.
a2|moving|contract|78,79,80,81|집 계약 확인~Den Mietvertrag klären~Checking rental terms|관리비가 안내되어 있어요. 인터넷 요금도 포함인지 물어봐요.~Die Nebenkosten sind angegeben. Du fragst, ob Internet enthalten ist.~The maintenance fee is listed. You ask whether internet is included.
a2|hospital|appointment|35,36|진료 전 확인~Vor dem Arzttermin~Before a medical appointment|병원 접수처에서 일해요. 온 환자에게 예약했는지 물어봐요.~Du arbeitest am Empfang einer Arztpraxis und fragst, ob die Person einen Termin hat.~You work at a clinic reception desk and ask whether the patient has an appointment.
a2|transport|route|37,38,39,40,41,42|길과 환승 묻기~Route und Umsteigen~Routes and transfers|코엑스에 가려고 해요. 지하철 몇 호선을 타는지 물어봐요.~Du möchtest zum COEX und fragst nach der passenden U-Bahn-Linie.~You want to get to COEX and ask which subway line to take.
a2|shopping|purchase|43,44,45,46,47,48|가격과 교환~Preis und Umtausch~Prices and exchanges|가격이 조금 비싸다고 느껴요. 값을 깎아 달라고 부탁해요.~Dir ist der Preis etwas zu hoch. Du bittest um einen Preisnachlass.~You find the price a little high and ask for a discount.
a2|phone|contact|49,50,51,52|전화 연결과 메시지~Verbinden und Nachrichten~Connecting calls and messages|전화를 걸었어요. 현우 씨와 통화하고 싶어요.~Du rufst an und möchtest mit Hyunwoo sprechen.~You call and ask to speak to Hyunwoo.
a2|emergency|report|53,54,55|분실과 도난 신고~Verlust und Diebstahl melden~Reporting loss and theft|여권을 찾을 수 없어요. 여권을 잃어버렸다고 말해요.~Dein Reisepass ist weg. Du meldest den Verlust.~You cannot find your passport and say that you have lost it.
a2|partner_family|holiday|58,60,61,62,63|명절과 가족 이야기~Familie und Feiertage~Family and holidays|두 분과 고향 이야기를 시작해요. 고향이 어디인지 여쭤봐요.~Du sprichst mit zwei Personen über ihre Herkunft und fragst nach ihren Heimatorten.~You are talking to two people and respectfully ask where their hometowns are.
a2|partner_family|speech|59,64,65,72,73|분위기와 말투~Atmosphäre und Anrede~Atmosphere and speech style|방문 중 조용했던 이유를 설명해요. 아직 분위기를 파악하기 어려웠어요.~Du erklärst, warum du beim Besuch still warst: Du konntest die Stimmung noch nicht einschätzen.~You explain that you were quiet during the visit because you could not yet read the atmosphere.
a2|partner_family|stay|66,67,68,69,70,71|하룻밤 머물고 돌아가기~Übernachten und Heimfahren~Staying overnight and leaving|하룻밤 머물러요. 손님방에서 자면 되는지 물어봐요.~Du übernachtest und fragst, ob du im Gästezimmer schlafen sollst.~You are staying overnight and ask whether you should sleep in the guest room.
a2|theme_park_date|snack|84,85,86,87|서서 기다린 뒤 쉬기~Nach dem Warten ausruhen~Resting after a long wait|너무 오래 서 있었어요. 발바닥이 많이 아프다고 말해요.~Du hast lange gestanden und deine Fußsohlen tun sehr weh.~You have been standing for a long time and your feet really hurt.
a2|theme_park_date|photos|88,89|캐릭터와 사진~Maskottchen und Fotos~Mascots and photos|더운 날 인형 탈을 쓴 직원을 봤어요. 힘들겠다고 짐작해요.~Du siehst bei Hitze jemanden im Maskottchenkostüm und vermutest, wie anstrengend das ist.~You see a worker in a mascot costume on a hot day and imagine how hard that must be.
a2|theme_park_date|waterqueue|90,91,92,93|물놀이와 줄 기다리기~Wasserbahn und Warteschlangen~Water rides and queues|바지가 다 젖었어요. 그래도 곧 마를 거라고 말해요.~Deine Hose ist ganz nass, aber du rechnest damit, dass sie bald trocknet.~Your trousers are soaked, but you expect them to dry soon.
'''
ROWS += '''
b1|weather|season|1,13|날씨와 산책~Wetter und Spaziergänge~Weather and walks|산책하기 좋은 날씨라며 상대의 공감을 구해요.~Du findest das Wetter ideal zum Spazierengehen und suchst Zustimmung.~You comment that the weather is perfect for a walk and invite agreement.
b1|mood|day|2,14|하루와 피로~Der Tag und die Müdigkeit~The day and fatigue|하루가 어땠는지 상대에게 정중하게 물어봐요.~Du erkundigst dich höflich, wie der Tag der anderen Person war.~You politely ask how the other person's day was.
b1|weekend|rest|3,15|쉬는 날 보내기~Freie Tage gestalten~Spending days off|보통 쉬는 날을 어떻게 보내는지 물어봐요.~Du fragst, wie die andere Person normalerweise ihre freien Tage verbringt.~You ask how the other person usually spends days off.
b1|food|recommend|4,16|먹어 본 음식과 추천~Essen und Empfehlungen~Food experiences and recommendations|최근에 맛있게 먹은 음식이 있는지 물어봐요.~Du fragst nach etwas, das der anderen Person kürzlich gut geschmeckt hat.~You ask whether the other person has eaten anything especially good recently.
b1|daily|rhythm|5,17|하루의 리듬~Der Rhythmus des Tages~The rhythm of the day|아침 커피가 맛있었어요. 덕분에 하루가 기분 좋게 시작됐다고 말해요.~Der Kaffee war gut und hat dir einen schönen Start in den Tag beschert.~The morning coffee tasted good and made for a pleasant start to your day.
b1|screen|recommend|6,18|볼 만한 작품 추천~Sehenswerte Serien und Filme~Recommending something to watch|요즘 볼 만한 드라마를 추천받고 싶어요.~Du suchst eine sehenswerte Serie.~You want a recommendation for a drama worth watching these days.
b1|music|listening|7,19|음악 취향과 기분~Musikgeschmack und Stimmung~Music tastes and mood|즐겨 듣는 음악 장르가 있는지 정중하게 물어봐요.~Du fragst höflich nach einem bevorzugten Musikgenre.~You politely ask whether the other person has a favorite music genre.
b1|hobby|afterwork|8,20|일과 후의 취미~Hobbys nach Feierabend~Hobbies after work|퇴근 후 주로 무엇을 하며 쉬는지 물어봐요.~Du fragst, wie die andere Person nach der Arbeit entspannt.~You ask how the other person usually relaxes after work.
b1|travel|experience|9,21|여행의 기억과 방식~Reiseerinnerungen und Reisestil~Travel memories and habits|가장 기억에 남는 여행지가 어디인지 물어봐요.~Du fragst nach dem Reiseziel, das am stärksten in Erinnerung geblieben ist.~You ask which travel destination was the most memorable.
b1|work_study|working|10,22,76,77,78|일의 보람과 근무 조건~Arbeit und Arbeitsbedingungen~Work and working conditions|일하면서 언제 가장 보람을 느끼는지 물어봐요.~Du fragst, wann die Arbeit besonders erfüllend ist.~You ask when work feels most rewarding.
b1|work_study|coordination|45,46,47,48,71|일정과 업무 조율~Termine und Aufgaben abstimmen~Coordinating schedules and tasks|회의 시간이 바뀌었어요. 새 시간에 참석 가능한지 확인해요.~Der Besprechungstermin hat sich geändert. Du fragst, ob die Teilnahme möglich ist.~The meeting time has changed. You check whether the other person can attend.
b1|family|contact|11,23|가족과 연락하기~Kontakt zur Familie~Keeping in touch with family|가족과 자주 연락하는 편인지 물어봐요.~Du fragst, ob die andere Person regelmäßig Kontakt zur Familie hat.~You ask whether the other person tends to keep in frequent contact with family.
b1|health|habits|12,24|건강을 위한 습관~Gewohnheiten für die Gesundheit~Health habits|건강을 위해 따로 하는 운동이 있는지 물어봐요.~Du fragst nach Sport, den die andere Person gezielt für ihre Gesundheit macht.~You ask whether the other person does any particular exercise for their health.
b1|kpop|favorites|25,26|즐겨 듣는 그룹과 최애~Lieblingsgruppen und Lieblingsmitglieder~Favorite groups and members|요즘 어느 그룹의 노래를 많이 듣는지 물어봐요.~Du fragst, welche Gruppe die andere Person gerade oft hört.~You ask which group's music the other person listens to a lot these days.
b1|dating|gettingtoknow|27,28|이상형과 연애 근황~Wunschpartner und Dating~Ideal partners and dating news|연애 이야기를 하며 이상형을 물어봐요.~Im Gespräch über Beziehungen fragst du nach dem idealen Partnertyp.~While discussing relationships, you ask what the person's ideal partner is like.
b1|interview|prepare|29,30,74|면접 준비와 일정 변경~Vorbereitung und Terminänderung~Interview preparation and rescheduling|면접을 많이 준비했는지 물어봐요.~Du fragst, ob sich die andere Person gründlich auf das Vorstellungsgespräch vorbereitet hat.~You ask whether the other person has prepared a lot for the interview.
b1|job_hunting|requirements|31,32,73,75|지원 분야와 자격~Bewerbungsfelder und Voraussetzungen~Application fields and requirements|취업 시장이 요즘 어떤지 의견을 물어봐요.~Du fragst nach der aktuellen Lage auf dem Arbeitsmarkt.~You ask what the job market is like these days.
b1|moving|settling|33,34,72|이사 준비와 새집~Umzugsplanung und neues Zuhause~Moving plans and a new home|이사한 사람에게 새집이 어떤지 물어봐요.~Nach einem Umzug fragst du, wie das neue Zuhause ist.~After someone moves, you ask what their new home is like.
b1|hospital|symptoms|35,36|증상과 처방전~Symptome und Rezept~Symptoms and prescriptions|증상이 시작된 시점을 물어봐요.~Du fragst, seit wann die Beschwerden bestehen.~You ask when the symptoms began.
b1|transport|commute|37,38|노선 확인과 출근길~Busroute und Arbeitsweg~Bus routes and commuting|시청역에 가려고 해요. 이 버스가 그곳에 가는지 물어봐요.~Du fragst jemanden, ob dieser Bus zur Station City Hall fährt.~You ask whether someone knows if this bus goes to City Hall Station.
b1|shopping|purchase|39,40|구매와 환불 조건~Kaufen und Rückgabe~Purchases and refunds|물건을 사기 전에 교환이나 환불이 가능한지 확인해요.~Vor dem Kauf fragst du nach Umtausch oder Erstattung.~Before buying, you check whether exchange or refund is possible.
b1|shopping|repair|53,54|수리 일정과 비용~Reparaturtermin und Kosten~Repair scheduling and costs|수리 기사 방문 시간을 오늘 안에 확인하고 싶어요.~Du möchtest den Besuchstermin des Reparaturdienstes noch heute klären.~You want to confirm the repair technician's visit time by the end of today.
b1|phone|availability|41,42|통화 시간 배려하기~Auf die Gesprächszeit achten~Checking availability for a call|지금 통화해도 되는지 묻고, 어렵다면 나중에 연락하겠다고 해요.~Du fragst, ob ein Gespräch gerade passt, und bietest einen späteren Rückruf an.~You ask whether now is a good time to talk and offer to call later.
b1|phone|coordination|49,50,51,52|전화와 메일로 조율하기~Telefonische und schriftliche Abstimmung~Coordinating by phone and email|담당자가 없어요. 대신 확인해 줄 수 있는지 정중하게 부탁해요.~Die zuständige Person ist abwesend. Du bittest jemanden, die Sache stattdessen zu prüfen.~The person responsible is away. You politely ask someone else to check instead.
b1|emergency|preparedness|43,44|신고와 비상 연락처~Meldung und Notfallkontakte~Reporting and emergency contacts|지갑을 잃어버렸어요. 어디에 신고하는지 물어봐요.~Du hast dein Portemonnaie verloren und fragst, wo du den Verlust melden sollst.~You lost your wallet and ask where to report it.
b1|partner_family|privacy|55,56,57,58|민감한 질문에 답하기~Auf persönliche Fragen reagieren~Responding to sensitive questions|가족이 결혼 계획을 물으면 어떻게 답할지 조언을 구해요.~Du suchst Rat für den Fall, dass die Familie nach Hochzeitsplänen fragt.~You ask for advice on responding if the family asks about marriage plans.
b1|partner_family|voice|59,60,61,62|직접 말하고 예절 확인하기~Selbst sprechen und Umgangsformen klären~Speaking for yourself and checking etiquette|현우가 계속 통역해 줘요. 이러다 내가 직접 말할 기회가 없어질까 걱정돼요.~Hyunwoo dolmetscht immer wieder für dich. Du fragst dich, ob du so überhaupt noch selbst zu Wort kommst.~Hyunwoo keeps interpreting for you. You wonder whether you will still get a chance to speak for yourself.
b1|partner_family|arrange|63,64,69,70|방과 명절 일정 조율~Zimmer und Besuchstermine abstimmen~Coordinating rooms and holiday visits|함께 머물 방을 정해요. 어떤 방 배정이 편할지 여쭤봐요.~Ihr verteilt die Zimmer. Du fragst, welche Aufteilung angenehm wäre.~You are arranging rooms and ask what allocation would be comfortable.
b1|partner_family|reflection|65,66,67,68|방문 뒤 소통하기~Nach dem Besuch in Kontakt bleiben~Communicating after a visit|방문 뒤 오늘 실수한 것이 있었는지 솔직하게 알려 달라고 해요.~Nach dem Besuch bittest du um Rückmeldung zu möglichen Fehlern.~After the visit, you ask for honest feedback about any mistakes you made today.
b1|theme_park_date|arrival|79,80,81|날씨와 방문 준비~Wetter und Vorbereitung~Weather and preparation|날씨가 정말 좋아요. 놀이공원에 오기 좋은 날이라고 말해요.~Das Wetter ist herrlich. Du findest den Tag ideal für den Freizeitpark.~The weather is lovely. You say it is a perfect day to visit the theme park.
b1|theme_park_date|thrill|82,83,84,85,86|놀이기구의 스릴~Der Nervenkitzel einer Fahrt~The thrill of a ride|롤러코스터가 올라갈 때 나는 소리를 좋아한다고 말해요.~Du magst das Klackern der Achterbahn beim Hochfahren.~You say you love the clicking sound as the roller coaster climbs.
b1|theme_park_date|afterride|87,88|타고 난 뒤 소감~Nach der Fahrt~After the ride|사진을 봤어요. 내 표정이 이상해서 사진이 웃기다고 말해요.~Auf dem Foto findest du deinen eigenen Gesichtsausdruck seltsam und lustig.~You look at the photo and find it funny because your own expression looks strange.
b2|weather|precautions|1,13|날씨 변화에 대비하기~Auf Wetterwechsel reagieren~Preparing for changing weather|최근 낮과 밤의 기온 차 때문에 감기에 걸리기 쉽다고 느꼈어요.~Du hast den Eindruck, dich bei den großen Temperaturunterschieden leichter zu erkälten.~You have the impression that you catch colds more easily when temperatures swing a lot.
b2|mood|feelings|2,14,71,77,79|바쁨과 감정 조절~Stress und Gefühle~Busyness and managing feelings|너무 바빠서 시간이 어떻게 지나는지 모른다고 말해요.~Du bist so beschäftigt, dass du kaum merkst, wie die Zeit vergeht.~You say you have been so busy that you hardly notice time passing.
b2|mood|reading|57,58,59,60|글을 읽고 나눈 감상~Über einen Text sprechen~Discussing a text|글을 읽은 뒤 어떤 부분이 가장 오래 마음에 남았는지 물어봐요.~Du fragst, welche Textstelle nach dem Lesen am längsten nachgewirkt hat.~You ask which part of the text stayed with the other person longest after reading.
b2|weekend|plans|3,15|계획과 실제 주말~Pläne und das wirkliche Wochenende~Plans and actual weekends|주말에 다른 계획이 없다는 조건으로 함께 바람 쐬러 가자고 해요.~Du schlägst einen gemeinsamen Ausflug vor, falls am Wochenende noch nichts geplant ist.~You suggest going out for fresh air together if there are no other weekend plans.
b2|food|eatingout|4,16|같이 또는 혼자 먹기~Gemeinsam oder allein essen~Eating together or alone|가보고 싶은 맛집이 있으면 다음에 함께 가자고 제안해요.~Du bietest an, nächstes Mal gemeinsam ein gewünschtes Restaurant auszuprobieren.~You suggest trying a restaurant together next time if there is one the other person wants to visit.
b2|daily|overload|5,17,67,80|바쁜 생활 조정하기~Den vollen Alltag abstimmen~Adjusting a busy routine|요즘 출근길이 막혀서 평소보다 일찍 출발하게 됐다고 말해요.~Wegen der Staus auf dem Arbeitsweg gehst du inzwischen früher los.~You say traffic on your commute has been making you leave earlier than usual.
b2|daily|decisions|53,54,55,56|결정과 타협~Entscheiden und Kompromisse finden~Decisions and compromise|중요한 결정을 앞두고 어떤 기준을 가장 중요하게 보는지 물어봐요.~Vor einer wichtigen Entscheidung fragst du nach dem wichtigsten Kriterium.~Before a major decision, you ask which criterion matters most.
b2|daily|sharedspace|73,74,75,76|공용 공간에서 조율하기~Gemeinsame Räume nutzen~Coordinating shared spaces|공용 세탁기를 쓰려는 시간이 겹쳤어요. 이번에 어떻게 나눠 쓸지 의논해요.~Eure Waschzeiten überschneiden sich. Du möchtest eine Aufteilung vereinbaren.~Your times for using the shared washing machine overlap. You discuss how to share it this time.
b2|daily|settling|105,106,111,114|새 이웃과 주거 정보~Neue Nachbarn und Wohninformationen~New neighbors and housing information|새 이웃들이 가장 필요하다고 했던 정보를 물어봐요.~Du fragst, welche Informationen die neu Zugezogenen selbst am nötigsten fanden.~You ask what information new neighbors themselves said they needed most.
b2|daily|access|117,118|참여와 접근 장벽~Teilhabe und Zugangshürden~Participation and access barriers|사회 통합을 언어 시험 점수 하나로 평가할 수 있는지 의문을 제기해요.~Du hinterfragst, ob Sprachtestergebnisse allein Integration messen können.~You question whether language test scores alone can measure social integration.
b2|screen|watching|6,18,69|볼거리와 화면 습관~Serien und Bildschirmgewohnheiten~Viewing choices and screen habits|요즘 볼 만한 작품을 못 찾아서 추천을 부탁해요.~Du findest gerade nichts Sehenswertes und fragst nach einer Empfehlung.~You have not found anything worth watching lately and ask for a recommendation.
b2|screen|language|61,62,63,64|온라인 표현과 어감~Online-Sprache und Tonfall~Online expressions and tone|어떤 표현이 불편하게 들릴 수 있는 이유를 함께 살펴보자고 해요.~Du schlägst vor, gemeinsam zu überlegen, warum ein Ausdruck unangenehm wirken kann.~You suggest considering together why an expression might sound uncomfortable.
b2|screen|sharing|68,108|관심을 행동으로 옮기기~Von Aufmerksamkeit zur Handlung~Turning attention into action|링크 제목은 자극적이지만 내용은 불분명해요. 공유해도 될지 고민해요.~Ein Link hat eine reißerische Überschrift, aber unklaren Inhalt. Du überlegst, ob du ihn teilen solltest.~A link has a sensational headline but unclear content. You wonder whether to share it.
b2|music|routine|7,19|일상 속 음악~Musik im Alltag~Music in daily life|일하면서 음악을 들으면 집중이 더 잘되는 편이라고 말해요.~Du konzentrierst dich bei der Arbeit meist besser mit Musik.~You say you tend to concentrate better when you listen to music while working.
b2|hobby|balance|8,20|스트레스와 취미 시간~Stress und Zeit für Hobbys~Stress and time for hobbies|스트레스를 푸는 자기만의 방법이 있는지 물어봐요.~Du fragst nach einer persönlichen Methode zum Stressabbau.~You ask whether the other person has their own way of relieving stress.
b2|travel|memories|9,21|여행의 바람과 기억~Reisewünsche und Erinnerungen~Travel wishes and memories|언젠가 시간이 되면 꼭 가보고 싶은 나라가 있다고 말해요.~Du erzählst von einem Land, das du bei Gelegenheit unbedingt besuchen möchtest.~You say there is a country you would really like to visit when you have time.
b2|work_study|balance|10,22,65,78|일과 피드백의 부담~Arbeit, Feedback und Grenzen~Work, feedback and limits|일이 많아 정신없지만 배우는 것도 많다고 말해요.~Es ist viel los bei der Arbeit, aber du lernst auch viel.~You say work is hectic, but you are also learning a lot.
b2|work_study|meeting|66,70,72|회의 흐름과 근거~Besprechungsverlauf und Belege~Meeting focus and evidence|회의가 자꾸 주제를 벗어나요. 흐름을 잡을 방법을 물어봐요.~Die Besprechung schweift ständig ab. Du suchst eine Möglichkeit, sie zu lenken.~The meeting keeps going off topic. You ask how to bring it back on track.
b2|family|distance|11,23|떨어져 사는 가족~Familie auf Distanz~Family at a distance|멀리 살면서 가족의 소중함을 더 느끼게 됐다고 말해요.~Durch die Entfernung ist dir deine Familie noch wichtiger geworden.~You say living far away has made you appreciate your family more.
b2|health|body|12,24|운동 뒤 몸의 변화~Veränderungen durch Bewegung~Changes after starting exercise|운동을 시작한 뒤 컨디션이 좋아진 것 같다고 말해요.~Seit du Sport treibst, fühlst du dich offenbar fitter.~You say you feel your condition has improved since you started exercising.
b2|kpop|participation|25,26,107,112|팬 활동과 참여~Fan-Aktivitäten und Teilhabe~Fan activities and participation|컴백 무대를 보려고 음악방송까지 챙겨 보게 됐다고 말해요.~Für die Comeback-Auftritte schaust du inzwischen sogar Musiksendungen.~You say you have started keeping up with music shows to watch the comeback performances.
b2|dating|timing|27,28|설렘과 타이밍~Kribbeln und der richtige Moment~Excitement and timing|정식으로 사귀기 전 서로 마음을 알아가는 단계가 가장 설렌다고 말해요.~Du findest die Phase des gegenseitigen Interesses vor einer festen Beziehung besonders aufregend.~You say the stage of mutual interest before an official relationship feels the most exciting.
b2|interview|presentation|29,30,99|면접에서 나를 보여 주기~Sich im Gespräch präsentieren~Presenting yourself in an interview|압박 면접 때문에 매우 긴장했던 경험을 말해요.~Du erzählst, wie nervös dich ein Stressinterview gemacht hat.~You describe feeling very nervous because it was a pressure interview.
b2|job_hunting|experience|31,32,104|취업 준비의 경험~Erfahrungen bei der Jobsuche~Job-search experiences|서류 심사는 통과하지만 면접에서는 반복해서 떨어진다고 말해요.~Deine Unterlagen überzeugen, doch nach dem Gespräch kommen wiederholt Absagen.~You say you pass document screening but keep failing at the interview stage.
b2|job_hunting|systems|103,110,116|채용 절차 확인~Einstellungsverfahren hinterfragen~Examining recruitment procedures|회사에서 AI 선별 기준을 지원자에게 공개하는지 물어봐요.~Du fragst, ob die Firma ihre KI-Auswahlkriterien Bewerbenden mitteilt.~You ask whether the company tells applicants its AI screening criteria.
b2|moving|costs|33,34,109,113,115|이사와 주거비~Umzug und Wohnkosten~Moving and housing costs|이사를 마쳤는데 정리할 것이 아주 많다고 말해요.~Nach dem Umzug gibt es noch unglaublich viel aufzuräumen.~You say there is a mountain of organizing left after the move.
b2|hospital|waiting|35,36|진료받기 어려운 때~Wenn Arzttermine knapp sind~When medical appointments are hard to get|환절기라 병원에 사람이 많았다는 경험을 말해요.~Du berichtest, wie voll die Praxis beim Jahreszeitenwechsel war.~You describe how crowded the clinic was during the change of seasons.
b2|transport|timing|37,38|이동 시간 확인~Reisezeit prüfen~Checking journey times|이 열차가 공항까지 가장 빠른 경로인지 확인해 달라고 해요.~Du bittest um Bestätigung, ob dieser Zug die schnellste Verbindung zum Flughafen ist.~You ask for confirmation that this train is the fastest route to the airport.
b2|transport|housingtradeoff|101,102|출근길과 주거비 비교~Arbeitsweg und Wohnkosten abwägen~Weighing commute and housing costs|집의 월세 외에 매달 추가로 내는 돈이 얼마인지 물어봐요.~Du fragst nach den monatlichen Kosten zusätzlich zur Miete.~You ask how much must be paid each month in addition to rent.
b2|shopping|terms|39,40,48|구매와 보상 조건~Kauf- und Entschädigungsbedingungen~Purchase and compensation terms|구매 조건을 말로만 듣지 않고 서면으로 확인하고 싶어요.~Du möchtest die Kaufbedingungen schriftlich einsehen.~You want to check the purchase terms in writing.
b2|shopping|defect|45,46,81,82|반복되는 제품 문제~Wiederkehrende Produktfehler~Recurring product faults|제품 결함에 대해 담당 부서가 검토해 주기를 요청해요.~Du bittest die zuständige Abteilung, einen Produktmangel zu prüfen.~You ask the responsible department to review a product defect.
b2|phone|calltime|41,42,100|통화 시간과 기록~Gesprächszeit und Dokumentation~Call timing and records|지금 통화가 어려우면 가능한 시간을 알려 달라고 정중하게 요청해요.~Du bittest höflich um einen passenden Zeitpunkt, falls ein Gespräch gerade nicht möglich ist.~You politely ask for an available time if the person cannot talk now.
b2|phone|complaint|47,49,50,51,52|공식 문의와 후속 조치~Formelle Anfrage und weitere Schritte~Formal enquiries and follow-up action|이미 접수된 민원이 어디까지 처리됐는지 서면으로 알려 달라고 해요.~Du bittest um schriftliche Auskunft zum Bearbeitungsstand einer eingereichten Beschwerde.~You request a written update on a complaint that has already been submitted.
b2|emergency|information|43,44|도움받을 곳과 정확한 정보~Zuständige Hilfe und genaue Angaben~Finding help and giving accurate details|긴급한 상황이라 도움을 줄 담당 부서로 연결해 달라고 해요.~In einer dringenden Situation bittest du um Verbindung mit der zuständigen Hilfestelle.~In an urgent situation, you ask to be connected to the department that can help.
b2|partner_family|schedule|83,84,85,86|양가 일정과 결정~Termine mit beiden Familien~Schedules with both families|배우자 쪽과 내 쪽 가족 방문 시간을 공평하게 나눌 방법을 물어봐요.~Du fragst, wie Besuche bei beiden Familien fair aufgeteilt werden können.~You ask how to divide visits fairly between your partner's family and your own.
b2|partner_family|etiquette|87,88,89,90|호칭과 의례 익히기~Anreden und Rituale kennenlernen~Learning forms of address and rituals|호칭을 잘못 사용하면 바로 알려 달라고 부탁해요.~Du bittest darum, bei einer falschen Anrede sofort korrigiert zu werden.~You ask to be told right away if you use the wrong form of address.
b2|partner_family|labor|91,92,93,94|돈과 명절 노동~Geld und Arbeit an Feiertagen~Money and holiday work|용돈으로 보통 얼마를 드리는지 물어봐요.~Du fragst nach der üblichen Höhe eines Geldgeschenks an die Eltern.~You ask how much people usually give the parents as spending money.
b2|partner_family|boundaries|95,96,97,98|관계를 지키며 선 긋기~Grenzen setzen und verbunden bleiben~Setting boundaries while staying close|선을 긋더라도 관계가 나빠지지 않게 말하는 방법을 물어봐요.~Du suchst eine Formulierung, mit der du Grenzen setzt, ohne die Beziehung zu belasten.~You ask how to set a boundary without damaging the relationship.
b2|theme_park_date|preferences|119,120,121,122|무서움과 서로의 취향~Angst und unterschiedliche Vorlieben~Fear and different preferences|유령의 집에 가고 싶었지만 상대가 무서운 것을 싫어해서 못 갔다고 돌아봐요.~Du wolltest ins Geisterhaus, hast aber wegen der Abneigung der anderen Person darauf verzichtet.~You look back on wanting to visit the haunted house but not going because the other person dislikes scary things.
b2|theme_park_date|belongings|123,124,125,126|분실물과 소지품~Fundsachen und persönliche Dinge~Lost property and belongings|조금 전 밖에서 커피를 마셨어요. 지금 갈색 지갑이 없어서 분실물 접수 여부를 물어봐요.~Du hast gerade draußen Kaffee getrunken. Jetzt fehlt deine braune Geldbörse, und du fragst, ob sie abgegeben wurde.~You were just having coffee outside. Your brown wallet is now missing, so you ask whether it has been handed in.
b2|theme_park_date|afterwards|127,128|스트레스 해소와 사진 선택~Stressabbau und Fotoauswahl~Stress relief and choosing photos|마음껏 소리를 질러 스트레스가 풀린 듯하지만 목은 아프다고 말해요.~Das Schreien hat wohl Stress abgebaut, aber jetzt tut dein Hals weh.~You say screaming seems to have relieved your stress, though your throat hurts.
'''
ROWS += '''
c1|weather|coverage|45,46|날씨 대책의 효과와 전달~Wirkung und Reichweite von Wetterschutz~Weather measures and warning coverage|폭염 대책 평가에서 평균 기온만 봐도 충분한지 질문해요.~Du hinterfragst, ob die Durchschnittstemperatur zur Bewertung von Hitzemaßnahmen ausreicht.~You question whether average temperature alone is enough to evaluate heatwave measures.
c1|mood|responsibility|47,48|번아웃의 원인과 책임~Ursachen und Verantwortung bei Burnout~Causes and responsibility for burnout|번아웃 설문에서 업무량과 통제감을 구별해 물었는지 확인해요.~Du prüfst, ob eine Burnout-Umfrage Arbeitsmenge und wahrgenommene Kontrolle getrennt erfasst hat.~You check whether a burnout survey asked separately about workload and sense of control.
c1|weekend|access|49,50|주말 공간의 접근성~Zugang zu Wochenendangeboten~Access to weekend activities|행사가 무료라는 이유만으로 누구나 실제로 참여할 수 있다고 보는지 질문해요.~Du fragst, ob freier Eintritt tatsächlich Zugang für alle gewährleistet.~You question whether free admission actually guarantees access to an event.
c1|food|definition|51,52|음식 통계와 전통의 기준~Essenspreise und Tradition definieren~Defining food prices and tradition|외식 물가 통계에 배달비와 최소 주문 금액도 들어갔는지 물어봐요.~Du fragst, ob Liefergebühren und Mindestbestellwerte im Preisindex enthalten sind.~You ask whether delivery fees and minimum order amounts are included in the dining-out price index.
c1|daily|access|1,2,7,16|이용자의 접근과 부담~Zugang und Belastung der Betroffenen~Access and burdens for users|새 안내 방식을 도입했어요. 접근성이 실제로 나아졌는지 확인할 방법을 의논해요.~Eine neue Informationsform wurde eingeführt. Du suchst eine Prüfung ihrer tatsächlichen Zugänglichkeit.~A new information format has been introduced. You discuss how to check whether it really improved accessibility.
c1|daily|uncertainty|9,10,12|불확실할 때 알리기~Bei Unsicherheit informieren~Communicating under uncertainty|확인된 정보가 적어요. 첫 공지에서 무엇을 먼저 밝혀야 할지 의논해요.~Es ist wenig bestätigt. Du besprichst, was in der ersten Mitteilung Vorrang haben sollte.~Little has been confirmed. You discuss what the first announcement should make clear first.
c1|daily|continuity|13,15|좋은 시도를 지속하기~Gute Ansätze dauerhaft umsetzen~Making good initiatives last|취지가 좋은 행사가 일회성으로 끝나지 않을 조건을 물어봐요.~Du fragst, was eine sinnvolle Veranstaltung braucht, damit sie kein einmaliges Ereignis bleibt.~You ask what is needed to keep a worthwhile event from being a one-off.
c1|daily|housing|33,34|주거 통계와 지원 접근~Wohnungsdaten und Zugang zu Förderung~Housing statistics and access to support|월세 평균이 안정적이라는 설명을 듣고 신규 계약도 포함된 수치인지 물어봐요.~Die Durchschnittsmiete gilt als stabil. Du fragst, ob neue Verträge darin enthalten sind.~Average rent is said to be stable. You ask whether new contracts are included.
c1|daily|settlement|37,38,43|일자리와 정착 여건~Arbeit und Ankommen vor Ort~Jobs and conditions for settling|인력이 부족한 지역에 자격 인정 상담도 제공되는지 물어봐요.~Du fragst, ob Regionen mit Personalmangel auch Beratung zur Anerkennung von Qualifikationen anbieten.~You ask whether areas with labor shortages also offer advice on recognition of qualifications.
c1|screen|evidence|25,26|영상의 주장과 근거~Behauptungen und Belege in Videos~Claims and evidence in videos|영상에서 연구를 소개했어요. 표본 인원도 밝혔는지 물어봐요.~Ein Video berichtet über eine Untersuchung. Du fragst, ob die Stichprobengröße genannt wurde.~A video presents research. You ask whether it stated the sample size.
c1|screen|ai|72,73,74|AI 표시와 실제 감독~KI-Kennzeichnung und echte Aufsicht~AI labels and real oversight|AI로 제작했다는 표시가 있다는 설명을 듣고 그것만으로 충분한지 질문해요.~Ein Inhalt ist als KI-generiert gekennzeichnet. Du fragst, ob das allein genügt.~Content is labeled as AI-generated. You ask whether that alone is sufficient.
c1|music|metrics|53,54|음악 성과를 읽는 법~Musikerfolg einordnen~Interpreting music metrics|스트리밍 순위가 실제 취향을 얼마나 드러내는지 질문해요.~Du fragst, wie aussagekräftig Streaming-Ranglisten für den tatsächlichen Musikgeschmack sind.~You ask how much streaming rankings reveal about actual listening preferences.
c1|hobby|limits|27,28|게임 시간 제한의 효과~Wirksamkeit von Spielzeitlimits~The effectiveness of gaming limits|게임 시간 제한이 효과가 있었다는 자료를 본 적이 있는지 물어봐요.~Du fragst nach Belegen dafür, dass Spielzeitlimits tatsächlich wirken.~You ask whether the other person has seen evidence that gaming time limits actually work.
c1|travel|impact|55,56|관광의 효과와 주민 생활~Tourismuswirkung und Alltag der Anwohner~Tourism effects and residents' lives|관광객이 늘었다는 수치만으로 지역 경제 효과를 말해도 되는지 질문해요.~Du hinterfragst, ob mehr Gäste allein einen wirtschaftlichen Nutzen für die Region belegen.~You question whether increased visitor numbers alone demonstrate benefits to the local economy.
c1|work_study|evidence|3,17,18|자료에서 결론까지~Von Daten zu Schlussfolgerungen~From evidence to conclusions|연구 결과가 가설을 지지하는지, 자료가 아직 부족한지 판단을 구해요.~Du fragst, ob ein Ergebnis die Hypothese stützt oder die Daten dafür noch nicht ausreichen.~You ask whether a result supports the hypothesis or the evidence is still insufficient.
c1|work_study|reporting|4,8,11,23|한계와 오류를 공개하기~Grenzen und Fehler offenlegen~Disclosing limitations and errors|연구의 한계를 발표에서 어느 정도 설명해야 흐름을 해치지 않을지 의논해요.~Du besprichst, wie ausführlich Studiengrenzen genannt werden sollten, ohne den Vortrag zu stören.~You discuss how fully to explain research limitations without disrupting the presentation.
c1|work_study|cost|14|도입비와 유지비~Anschaffung und laufende Kosten~Upfront and ongoing costs|설치비는 낮지만 유지비는 높은 장비를 선택해도 될지 물어봐요.~Du fragst, ob ihr ein Gerät mit niedrigen Installationskosten, aber hohen Wartungskosten wählen solltet.~You ask whether to choose equipment with low installation costs but high maintenance costs.
c1|work_study|ai|35,36,75|AI의 누락과 설명~KI: Ausschlüsse und Erklärungen~AI exclusions and explanations|AI 도입 뒤 처리 속도 외에 누가 더 자주 배제되는지도 확인했는지 물어봐요.~Du fragst, ob nach der Einführung der KI neben der Geschwindigkeit auch geprüft wurde, wer häufiger ausgeschlossen wird.~You ask whether the evaluation of AI checked who gets left out more often, as well as speed.
c1|family|care|57,58|돌봄과 생활 조건~Sorgearbeit und Lebensbedingungen~Care and living conditions|돌봄 지원을 적게 이용하는 이유를 신청자에게 직접 물었는지 확인해요.~Du fragst, ob Antragstellende selbst nach den Gründen für die geringe Nutzung von Betreuungsangeboten gefragt wurden.~You check whether applicants themselves were asked why use of care support is low.
c1|health|evidence|6,24|개인 경험과 위험 설명~Persönliche Erfahrung und Risikokommunikation~Personal experience and explaining risk|연구 결과와 내 경험이 다를 때 어떻게 말할지 의논해요.~Deine Erfahrung weicht von Studienergebnissen ab. Du suchst einen passenden Umgang damit im Gespräch.~Your experience differs from research findings. You discuss how to talk about that.
c1|kpop|labor|29,30,39,76|팬 번역의 지속 가능성~Fan-Übersetzungen langfristig organisieren~Sustaining fan translation|번역 계정을 몇 명이 돌아가며 운영하는지 물어봐요.~Du fragst, wie viele Personen sich mit den Übersetzungen des Accounts abwechseln.~You ask how many people take turns translating for the account.
c1|kpop|reach|40,44,77|노출과 선호, 현지화~Sichtbarkeit, Vorlieben und Lokalisierung~Exposure, preference and localization|조회수가 높아도 추천 화면에 오래 나왔을 수 있으니 선호와 구분해야 한다고 말해요.~Du weist darauf hin, dass ein Beitrag oft aufgerufen werden kann, weil er lange unter den Empfehlungen zu sehen war. Die vielen Aufrufe allein verraten also wenig über die Vorlieben des Publikums.~You point out that high views may result from prolonged recommendation exposure and should be distinguished from preference.
c1|dating|safety|31,32|안전과 선택권 확인~Sicherheit und Wahlmöglichkeiten prüfen~Checking safety and choice|앱에 신고한 뒤 처리 결과도 알려 주는지 물어봐요.~Du fragst, ob die App nach einer Meldung über das Ergebnis informiert.~You ask whether the app reports the outcome after a complaint is filed.
c1|interview|assessment|59,60|면접 평가 기준 살피기~Interviewkriterien prüfen~Examining interview criteria|평가표의 문화 적합성이 구체적으로 어떤 행동으로 측정되는지 물어봐요.~Du fragst, an welchen Verhaltensweisen kulturelle Passung im Bewertungsbogen gemessen wird.~You ask which behaviors are used to measure cultural fit on the interview assessment form.
c1|job_hunting|screening|42,61|자동 선별의 오류~Fehler automatischer Vorauswahl~Errors in automated screening|자동 선별 정확도를 말할 때 집단별 오류까지 검토했는지 물어봐요.~Du fragst, ob die behauptete Auswahlgenauigkeit auch Fehler nach Gruppen berücksichtigt.~You ask whether claims of screening accuracy also account for errors across groups.
c1|moving|data|41,62|월세 평균의 범위~Was Mietdurchschnitte erfassen~What rent averages cover|월세 평균 자료를 보고 신규 계약이 충분히 포함됐는지 확인해요.~Du prüfst, ob neue Mietverträge in den Durchschnittsdaten ausreichend vertreten sind.~You check whether new rental contracts are adequately represented in the average rent data.
c1|hospital|access|63,64|진료 대기와 예약 접근~Wartezeiten und Buchungszugang~Waiting times and booking access|예약 대기 시간을 진료과별로 나누어 공개했는지 물어봐요.~Du fragst, ob Terminwartezeiten getrennt nach Fachabteilungen veröffentlicht wurden.~You ask whether appointment waiting times were published separately by department.
c1|transport|access|5,65|이동의 접근성~Zugängliche Mobilität~Accessible travel|엘리베이터가 고장 났어요. 계단 이용이 어려운 사람에게 안내할 대안을 의논해요.~Der Aufzug ist außer Betrieb. Du besprichst Alternativen für Menschen, denen das Treppensteigen schwerfällt.~The elevator is out of order. You discuss alternatives for someone who has difficulty using stairs.
c1|shopping|claims|66,67|친환경과 할인 주장 확인~Umwelt- und Rabattangaben prüfen~Checking environmental and discount claims|친환경 표시의 기준과 검증 기관이 공개됐는지 물어봐요.~Du fragst nach veröffentlichten Kriterien und der Prüfstelle hinter einem Umweltlabel.~You ask whether an environmental label's criteria and verifying body are disclosed.
c1|phone|transparency|68,69|추천과 녹음의 투명성~Transparenz bei Beratung und Aufzeichnung~Transparency in recommendations and recording|요금제 추천이 실제 사용량보다 판매 수수료에 영향을 받는 건 아닌지 확인해요.~Du hinterfragst, ob Provisionen die Tarifempfehlung stärker beeinflussen als die Nutzung.~You question whether sales commissions influence the plan recommendation more than usage does.
c1|emergency|warnings|70,71|대피 안내와 경보의 위험~Evakuierung und Warnrisiken~Evacuation guidance and warning risks|대피 안내가 이동이 어려운 사람까지 고려했는지 물어봐요.~Du fragst, ob die Evakuierungsanleitung Menschen mit eingeschränkter Mobilität berücksichtigt.~You ask whether evacuation guidance considers people with limited mobility.
c1|partner_family|identity|19,20|가족 안에서의 자리~Die eigene Stellung in der Familie~Your place in the family|며느리라는 호칭이 소속감을 주는지 역할에 가두는지 확신이 서지 않는다고 말해요.~Du bist unsicher, ob die Bezeichnung Schwiegertochter Zugehörigkeit schafft oder dich auf eine Rolle festlegt.~You are unsure whether being called the daughter-in-law includes you in the family or confines you to a role.
c1|partner_family|fairness|21,22|보이지 않는 일과 공평~Unsichtbare Arbeit und Fairness~Invisible work and fairness|명절의 눈에 보이지 않는 일까지 계산하면 누가 가장 많이 하는지 물어봐요.~Du fragst, wer an Feiertagen am meisten arbeitet, wenn unsichtbare Aufgaben mitzählen.~You ask who does the most work during the holidays when invisible tasks are included.
c1|theme_park_date|return|78,79,80,81|아쉬움에서 다음 약속으로~Aus Enttäuschung wird ein neuer Plan~Turning disappointment into another plan|꼭 타고 싶던 놀이기구가 오늘 운행하지 않는 듯해요. 아쉬움을 표현해요.~Die gewünschte Attraktion scheint heute außer Betrieb zu sein. Du drückst Enttäuschung aus.~The ride you really wanted seems to be closed today. You express disappointment.
c1|theme_park_date|uncertainty|82,83,84|농담과 엇갈리는 예상~Scherze und widersprüchliche Erwartungen~Jokes and competing expectations|바닥의 동전을 모으면 직원 커피값이 되겠다고 농담하고, 농담임을 분명히 해요.~Du scherzt, die Münzen am Boden könnten für Personalkaffee reichen, und kennzeichnest es als Witz.~You joke that the coins on the ground might buy the staff coffee and explicitly mark it as a joke.
c1|theme_park_date|reflection|85,86,87|즐거움과 자기 성찰~Freude und Selbstreflexion~Enjoyment and self-reflection|놀이공원에서는 크게 웃고 소리치는 것이 자연스러워 스트레스가 풀리는 것일 수도 있다고 추측해요.~Du vermutest, dass lautes Lachen und Schreien im Freizeitpark so selbstverständlich ist und vielleicht deshalb Stress abbaut.~You speculate that laughing and screaming loudly feels natural at the park and may explain its stress-relieving effect.
c2|weather|framing|45,46|기후 위험을 정의하는 기준~Klimarisiken definieren~Defining climate risk|기후 적응을 성공이라고 부를 때 어떤 손실을 정상으로 간주하는지 물어봐요.~Du fragst, welche Verluste als normal gelten, wenn Klimaanpassung als erfolgreich bezeichnet wird.~You ask which losses are treated as normal when climate adaptation is called successful.
c2|mood|empathy|5|동의와 공감의 차이~Zustimmung und Mitgefühl unterscheiden~Distinguishing agreement from empathy|상대의 선택에 반대하면서도 마음을 이해할 수 있는지 질문해요.~Du fragst, ob Mitgefühl möglich ist, ohne eine Entscheidung gutzuheißen.~You ask whether it is possible to empathize with someone without agreeing with their choice.
c2|mood|housing|33,34|안정과 감당 가능의 기준~Stabilität und Bezahlbarkeit definieren~Defining stability and affordability|월세가 안정됐다는 문장에서 기존 계약과 신규 계약을 따로 봤는지 물어봐요.~Du fragst, ob die Aussage über stabile Mieten alte und neue Verträge unterscheidet.~You ask whether a statement about stable rents distinguishes existing from new contracts.
c2|weekend|costs|47,48|자율성과 보이지 않는 비용~Freiwilligkeit und versteckte Kosten~Voluntariness and hidden costs|주말 노동이 자율적이라는 말에 거절할 때 치르는 비용도 드러나는지 질문해요.~Du fragst, ob die Bezeichnung freiwillige Wochenendarbeit auch den Preis einer Ablehnung sichtbar macht.~You question whether calling weekend work voluntary reveals the cost of refusing it.
c2|food|assumptions|49,50|가격과 표준화의 전제~Annahmen über Preise und Standards~Assumptions about prices and standards|합리적인 가격이라는 평가가 누구의 소득과 시간 비용을 기준으로 하는지 물어봐요.~Du fragst, wessen Einkommen und Zeitkosten einem als angemessen geltenden Preis zugrunde liegen.~You ask whose income and time costs underpin a price described as reasonable.
c2|daily|fairness|2,7,9|결과와 절차의 공정성~Faire Ergebnisse und faire Verfahren~Fair outcomes and fair procedures|좋은 결과가 나왔더라도 절차가 불공정했다면 결정을 받아들여야 하는지 질문해요.~Du fragst, ob ein gutes Ergebnis eine unfair zustande gekommene Entscheidung akzeptabel macht.~You question whether a decision should be accepted if its outcome is good but its procedure was unfair.
c2|daily|appeal|14,17,18|자동 심사에 이의 제기하기~Automatische Entscheidungen anfechten~Challenging automated decisions|자동 심사에 이의를 제기하려는 사람에게 어떤 절차가 보여야 할지 물어봐요.~Du fragst, welches Verfahren für Menschen sichtbar sein muss, die eine automatische Entscheidung anfechten wollen.~You ask what procedure must be visible to someone seeking to challenge an automated decision.
c2|daily|autonomy|16,24|감시와 철회의 경계~Grenzen von Überwachung und Widerruf~Limits to surveillance and withdrawal|안전을 이유로 한 감시를 어느 범위까지 허용할 수 있는지 물어봐요.~Du fragst nach den zulässigen Grenzen einer mit Sicherheit begründeten Überwachung.~You ask how far surveillance justified by safety should be permitted.
c2|daily|accountability|35,36|AI 오류와 구제 책임~KI-Fehler und Abhilfe~AI errors and remedies|AI가 틀렸을 때 이용 회사와 공급업체 중 누가 답해야 하는지 물어봐요.~Du fragst, ob bei einem KI-Fehler das nutzende Unternehmen oder der Anbieter Rede und Antwort stehen muss.~You ask whether the company using AI or its supplier should answer for an error.
c2|daily|framing|43,71,72,75|사회 문제의 책임 프레임~Gesellschaftliche Verantwortung rahmen~Framing responsibility for social issues|취업률이 높다는 사실을 통합 성공의 근거로 보는 전제가 왜 문제인지 질문해요.~Du hinterfragst die Annahme, eine hohe Beschäftigungsquote bedeute gelungene Integration.~You question the assumption that a high employment rate means integration has succeeded.
c2|screen|context|4,10,12,74|맥락과 발언권~Kontext und Mitsprache~Context and voice|같은 사건을 다룬 두 기사가 전혀 다른 인상을 주는 이유를 물어봐요.~Du fragst, warum zwei Artikel über dasselbe Ereignis so unterschiedlich wirken.~You ask why two reports about the same event give such different impressions.
c2|music|power|51,52|추천 권력과 팬덤의 경계~Empfehlungsmacht und Fandom-Grenzen~Recommendation power and fandom boundaries|플랫폼이 발견 기회를 준다는 말이 추천에 대한 권력을 가리고 있지는 않은지 질문해요.~Du hinterfragst, ob das Versprechen von Entdeckbarkeit die Empfehlungsmacht der Plattform verdeckt.~You ask whether the platform's promise of discoverability obscures its power over recommendations.
c2|hobby|sanctions|27,28|자동 계정 정지의 근거~Gründe automatischer Kontosperren~Grounds for automated account suspension|계정이 자동 정지될 때 그 사유가 얼마나 공개되는지 물어봐요.~Du fragst, wie ausführlich eine automatische Kontosperre begründet wird.~You ask how much of the reason is disclosed when an account is automatically suspended.
c2|travel|limits|53,54|관광의 한계와 책임~Grenzen und Verantwortung des Tourismus~Tourism limits and responsibility|관광지 수용력을 정의할 때 주민 생활권까지 포함했는지 확인해요.~Du fragst, ob bei der Definition der touristischen Belastungsgrenze auch der Lebensraum der Anwohner und ihr Recht darauf berücksichtigt wurden.~You check whether tourism capacity was defined to include residents' living space and rights.
c2|work_study|dissent|1,3,8,11|합의 속 소수 의견~Minderheitspositionen im Konsens~Minority views in consensus|다수의 안이 채택됐어도 소수 의견을 회의록에 남겨야 할지 물어봐요.~Du fragst, ob Minderheitspositionen nach Annahme des Mehrheitsvorschlags im Protokoll bleiben sollten.~You ask whether minority views should stay in the minutes even after the majority proposal is adopted.
c2|work_study|interpretation|6,23|해석의 여지와 권한~Interpretationsspielraum und Befugnisse~Room for interpretation and authority|결말을 열어 둔 작품을 어느 범위까지 해석할 수 있는지 질문해요.~Du fragst nach den Grenzen der Interpretation bei einem Werk mit offenem Ende.~You ask how far interpretation can go with a work that leaves its ending open.
c2|work_study|automation|13,15|자동 결정의 추적과 신뢰~Automatische Entscheidungen nachvollziehen~Tracing and trusting automated decisions|나중에 자동 결정의 이유를 추적할 수 있도록 지금 무엇을 기록할지 물어봐요.~Du fragst, was jetzt dokumentiert werden muss, damit eine automatische Entscheidung später nachvollziehbar bleibt.~You ask what must be recorded now so the reasons for an automated decision can be traced later.
c2|work_study|policy|37,38,73,76|정책의 성과와 선택권~Politikwirkung und Wahlfreiheit~Policy outcomes and freedom of choice|기사에서 통합 성공을 어떤 지표로 측정했는지 확인해요.~Du fragst, woran ein Artikel erfolgreiche Integration gemessen hat.~You ask how an article measured successful integration.
c2|work_study|forms_of_address|87,88,89,90|우리 팀의 호칭 정하기~Anreden im Team gemeinsam klären~Agreeing on forms of address in the team|새 팀에서 함께 일하기 시작했어요. 서로를 어떻게 부를지 함께 정하자고 제안해요.~Du fängst in einem neuen Team an. Du schlägst vor, gemeinsam zu klären, wie ihr einander ansprechen möchtet.~You are starting work in a new team. You suggest agreeing together on how to address one another.
c2|family|responsibility|55,56|가족 담론과 공공 책임~Familiendiskurs und öffentliche Verantwortung~Family discourse and public responsibility|저출생을 국가 경쟁력의 위기로만 말할 때 누구의 삶이 수단이 되는지 질문해요.~Du fragst, wessen Leben instrumentalisiert wird, wenn niedrige Geburtenzahlen nur als nationale Wettbewerbskrise gelten.~You ask whose lives are treated as instruments when low birth rates are framed solely as a crisis of national competitiveness.
c2|health|classification|57,58|위험 분류와 정책 비용~Risikokategorien und politische Kosten~Risk classifications and policy costs|건강 앱에서 위험군으로 분류되었을 때 누가 이의를 제기할 수 있는지 물어봐요.~Du fragst, wer die Risikogruppen-Einstufung einer Gesundheits-App anfechten kann.~You ask who can challenge a health app's classification of someone as high-risk.
c2|kpop|norms|31,32|팬 공동체의 말과 기준~Sprache und Normen in Fangruppen~Language and norms in fan communities|문제가 된 표현에 대해 공동체 내부에서 왜 문제인지 설명한 적이 있는지 물어봐요.~Du fragst, ob innerhalb der Gruppe erklärt wurde, warum ein Ausdruck problematisch ist.~You ask whether anyone within the community has explained why an expression is problematic.
c2|kpop|boundaries|39,40,44|진짜 팬의 경계와 재해석~Fan-Grenzen und lokale Neuinterpretationen~Fan boundaries and local reinterpretation|발표에서 사용한 진짜 팬이라는 기준을 누가 정했는지 물어봐요.~Du fragst, wer im Vortrag den Maßstab für echte Fans festgelegt hat.~You ask who set the standard for a real fan in the presentation.
c2|dating|perspective|29,30|관계 기억의 관점~Perspektiven auf Beziehungserinnerungen~Perspectives on relationship memories|지금 정리된 이야기가 누구의 관점을 따르는지 물어봐요.~Du fragst, aus wessen Perspektive die Geschichte gerade erzählt wird.~You ask whose perspective shapes the way the story is currently being told.
c2|interview|bias|59,60|평가의 편향과 책임~Bewertungsverzerrung und Verantwortung~Assessment bias and responsibility|잠재력이라는 기준에 평가자와 닮은 사람을 선호하는 편향이 숨어 있을 수 있다고 질문해요.~Du fragst, ob sich hinter dem Kriterium „Potenzial“ eine Vorliebe für Bewerbende verbirgt, die den Bewertenden ähneln.~You question whether the criterion of potential hides a preference for people similar to the evaluator.
c2|job_hunting|accountability|42,61|채용 도구와 독립적 이의 절차~Auswahltools und unabhängiger Widerspruch~Recruitment tools and independent appeals|자동 결정을 보조 도구라고 부르면 책임을 지는 주체도 달라지는지 질문해요.~Du fragst, ob die Bezeichnung Hilfswerkzeug statt automatischer Entscheidung die Verantwortungszuordnung verändert.~You ask whether calling something an assistance tool rather than an automated decision changes who is responsible.
c2|moving|affordability|41,62|감당 가능한 주거비의 기준~Bezahlbarkeit von Wohnraum definieren~Defining affordable housing|감당 가능한 집이라는 정의가 어떤 사람의 지출 구조를 전제로 하는지 물어봐요.~Du fragst, wessen Ausgabenstruktur der Definition bezahlbaren Wohnraums zugrunde liegt.~You ask whose spending pattern underlies the definition of affordable housing.
c2|hospital|consent|63,64|진료 알고리즘과 동의~Behandlungsalgorithmen und Einwilligung~Clinical algorithms and consent|진료 우선순위 알고리즘의 오류에 대해 병원과 공급자 중 누가 책임지는지 물어봐요.~Du fragst, ob das Krankenhaus oder der Anbieter für Fehler in einem Algorithmus verantwortlich ist, der die Reihenfolge der Behandlung bestimmt.~You ask whether the hospital or supplier is accountable for errors in an algorithm that prioritizes care.
c2|transport|distribution|65,66|이동 정책의 비교 기준~Verkehrspolitik und Vergleichsmaßstäbe~Transport policies and comparison standards|혼잡 요금이 이동 대안이 적은 사람에게 어떤 부담을 넘기는지 질문해요.~Du fragst, welche Belastung eine Staugebühr auf Menschen mit wenigen Verkehrsalternativen verlagert.~You ask what burden congestion pricing shifts onto people with few travel alternatives.
c2|shopping|choice|67,68|혜택이라는 말과 선택권~Vorteilsversprechen und Wahlfreiheit~Claims of benefits and consumer choice|개인화 가격을 맞춤 혜택이라고 이름 붙이면 차별의 가능성까지 없어지는지 질문해요.~Du fragst, ob die Bezeichnung maßgeschneiderter Vorteil das Diskriminierungsrisiko personalisierter Preise beseitigt.~You question whether calling personalized pricing a tailored benefit removes its potential for discrimination.
c2|phone|remedy|25,26|요금 이의와 실제 구제~Rechnungseinspruch und wirksame Abhilfe~Billing appeals and effective remedies|자동 계산된 요금에 이의를 제기하면 사람이 재검토하는지 물어봐요.~Du fragst, ob ein Mensch eine automatisch berechnete Gebühr nach einem Einspruch erneut prüft.~You ask whether a person reviews an automatically calculated charge after an appeal.
c2|phone|appeal_requirements|91,92,93,94|이의 신청 전에 확인할 것~Vor dem Einspruch nachfragen~Questions before an appeal|이의 신청을 준비하며 전화로 문의해요. 먼저 어떤 자료가 필요한지 안내를 요청해요.~Du bereitest einen Einspruch vor und rufst an. Zuerst möchtest du erfahren, welche Unterlagen du brauchst.~You call while preparing an appeal. First, you ask what documents you need.
c2|emergency|power|69,70|비상 권한의 종료와 책임~Ende von Notstandsbefugnissen und Verantwortung~Ending emergency powers and assigning responsibility|비상 권한에 종료 조건이 없으면 예외가 어떻게 상시 제도로 굳어지는지 질문해요.~Du fragst, wie fehlende Endbedingungen Notstandsbefugnisse zur Dauereinrichtung machen.~You ask how emergency powers without an end condition can turn an exception into a permanent system.
c2|partner_family|decisions|19,20|결정과 전달의 권한~Entscheiden und Entscheidungen mitteilen~Making and communicating decisions|결정하는 사람과 그 결정을 말로 전하는 사람이 다른 것 같다고 의견을 구해요.~Du vermutest, dass Entscheidung und Verkündung bei verschiedenen Personen liegen, und fragst nach einer Einschätzung.~You ask for a view on your impression that the person making decisions differs from the person voicing them.
c2|partner_family|authorship|21,22|역할을 넘어 내 이름으로~Mehr als eine Familienrolle~Being more than a family role|계속 이름 대신 가족 내 역할로 불리면 훗날 어떻게 기억될지 질문해요.~Du fragst, wie du später in Erinnerung bleibst, wenn man dich nur mit einer Rolle statt deinem Namen bezeichnet.~You ask how you will be remembered if you are addressed only by your role rather than your name.
c2|theme_park_date|sharedjoy|77,78,79|일상 밖에서 함께 느끼기~Gemeinsam außerhalb des Alltags~Shared feelings outside daily life|사람들의 웃음과 설레는 모습을 보고 놀이공원의 매력을 알 것 같다고 성찰해요.~Angesichts des Lachens und der Vorfreude glaubst du zu verstehen, was Menschen am Freizeitpark mögen.~Seeing people's laughter and excitement, you reflect that you may understand why people enjoy the park.
c2|theme_park_date|anticipation|80,81,82|공포 뒤 해방감과 기대~Erleichterung nach Angst und Vorfreude~Release after fear and anticipation|무서운데 또 타고 싶은 마음을 공포가 끝난 뒤의 해방감으로 설명할 수 있을지 생각해요.~Du vermutest, dass der Wunsch nach einer weiteren Fahrt mit der Erleichterung nach der Angst zusammenhängt.~You consider whether wanting another ride despite the fear is about enjoying the release afterward.
c2|theme_park_date|sharedmemory|83,84,85,86|완벽하지 않아도 함께한 하루~Ein gemeinsamer Tag trotz kleiner Pannen~A shared day despite imperfections|유령의 집을 포기한 아쉬움은 있지만 서로 즐길 수 있는 것을 고르는 게 더 중요하다고 말해요.~Du bedauerst den Verzicht aufs Geisterhaus, hältst aber gemeinsames Vergnügen für wichtiger.~You are disappointed about skipping the haunted house but say choosing something both can enjoy matters more.
'''

# Situation contrasts are authored against each scene's exact communicative goal.
# They are Korean choices intentionally shared across UI locales, not translations.
SCENE_OPTIONS = '''
a1.weather.outside|오늘은 비가 많이 오네요.|내일 날씨도 좋을까요?
a1.mood.today|오늘 기분이 별로예요.|어제는 기분이 좋았어요.
a1.weekend.plans|주말에 어디 갔어요?|평일에는 뭐 해요?
a1.food.meal|이거 맛이 좀 이상해요.|이 음식 만드는 게 어려워요.
a1.daily.routine|커피 마실래요?|커피 좋아해요?
a1.daily.turn|제 차례가 끝났어요?|다음에는 어디로 가요?
a1.screen.taste|그 드라마 너무 지루해요.|그 드라마 언제 시작해요?
a1.music.song|이 노래 제목이 뭐예요?|이 노래는 별로예요.
a1.hobby.drawing|취미 생활 자주 해요?|그림은 어디에서 배워요?
a1.travel.preferences|저 여행 별로 안 좋아해요.|제 여행은 끝났어요.
a1.travel.outing|여기서 사진 찍어도 돼요?|사진을 같이 볼까요?
a1.work_study.busy|일이 언제 끝나요?|일이 재미있어요?
a1.family.checkin|가족이 어디 살아요?|가족을 자주 만나요?
a1.health.rest|운동 끝났어요?|운동하러 어디 가요?
a1.kpop.interest|저 케이팝 잘 몰라요.|이 케이팝 노래 누가 불러요?
a1.dating.relationship|남자친구 어디에 있어요?|남자친구랑 언제 만나요?
a1.interview.nerves|아, 진짜 편안하네요.|면접이 벌써 끝났네요.
a1.job_hunting.preparation|요즘 회사에서 일하고 있어요.|취업 준비는 다 끝났어요.
a1.moving.newhome|저 다음 달에 이사해요.|저 이 집에 오래 살았어요.
a1.hospital.visit|오늘 병원에서 왔어요.|오늘 병원 문 열어요?
a1.transport.taxi|경복궁에서 기다려 주세요.|경복궁에서 왔어요.
a1.transport.public|이 버스가 명동에서 출발해요?|명동에 가는 지하철이 어디예요?
a1.shopping.choose|이거 하나 얼마예요?|이거 전부 있어요?
a1.shopping.service|몇 시에 문을 열어요?|오늘 가게가 쉬어요?
a1.phone.call|전화번호가 뭐예요?|나중에 전화할게요.
a1.phone.card|교통카드 얼마예요?|교통카드 어디에서 써요?
a1.emergency.help|이제 괜찮아요!|도움이 필요하세요?
a1.partner_family.arrival|어머님은 지금 어디 계세요?|어머님께 언제 전화하면 될까요?
a1.partner_family.holiday|아버님, 진지 준비해 드릴까요?|아버님, 내일 진지 같이 드실래요?
a1.partner_family.photos|현우 동생은 어디에 있어요?|현우 동생은 몇 살이에요?
a1.theme_park_date.rides|우리 저거 이미 탔지?|저거 타고 싶지 않아.
a1.theme_park_date.break|자리 없네. 조금만 더 서 있자.|저 자리는 누가 예약했어?
a1.theme_park_date.memory|우리 찍은 사진부터 볼까?|우리 저쪽에서 기다릴까?
a2.weather.weekend|지난 주말에 날씨 좋았어요?|이번 주말에 어디 갈까요?
a2.mood.condition|요즘은 전혀 피곤하지 않아요.|오늘만 조금 긴장돼요.
a2.weekend.arrange|지난 주말에 같이 산책했죠?|이번 주말에 혼자 산책하려고요.
a2.food.preferences|점심은 벌써 먹었어요?|점심에는 뭐 먹었어요?
a2.daily.morning|오늘 아침에 늦게 일어났어요.|내일 아침에 일찍 일어날 거예요.
a2.screen.watching|그 드라마 어제 끝났어요?|요즘 어떤 영화를 만들어요?
a2.music.preferences|음악 언제 들어요?|음악 소리 너무 커요?
a2.hobby.freetime|오늘 몇 시에 시간 있어요?|시간이 없을 때 어떻게 해요?
a2.travel.pastfuture|어디로 여행 다녀왔어요?|여행 언제 끝나요?
a2.work_study.activity|요즘 일을 어디에서 배워요?|지금 하는 일을 좋아해요?
a2.family.time|가족은 어디에 살아요?|주중에 혼자 뭐 해요?
a2.health.habits|보통 운동은 몇 시에 해요?|운동 좋아하게 됐어요?
a2.kpop.fan|그 아이돌은 언제 데뷔했어요?|아이돌 콘서트 언제 가요?
a2.dating.experience|그 사람을 어디서 만났어요?|그 사람은 무슨 일 해요?
a2.interview.application|면접은 어디에서 봐요?|면접 결과 언제 나와요?
a2.job_hunting.applications|어떤 회사에 다녔어요?|그 회사는 어디에 있어요?
a2.moving.logistics|언제 이사 가요?|누구랑 이사 가요?
a2.moving.contract|인터넷 요금은 언제 내요?|관리비는 매달 달라져요?
a2.hospital.appointment|진료 다 받으셨어요?|예약을 취소하실 거예요?
a2.transport.route|코엑스 근처 역에서는 몇 번 출구로 나가요?|코엑스에서 지하철은 몇 시에 끊겨요?
a2.shopping.purchase|비싸도 괜찮아요. 그냥 살게요.|조금 비싸니까 다른 걸 보여 주세요.
a2.phone.contact|현우 씨가 전화하셨나요?|현우 씨에게 제 번호를 알려 주세요.
a2.emergency.report|여권을 다시 찾았어요.|여권을 새로 신청했어요.
a2.partner_family.holiday|두 분은 지금 어디 사세요?|두 분은 언제 처음 만나셨어요?
a2.partner_family.speech|분위기를 잘 알아서 먼저 농담했어요.|조용히 있었지만 모든 말은 잘 이해했어요.
a2.partner_family.stay|손님방은 누가 청소했어요?|손님방에 짐만 두고 가도 돼요?
a2.theme_park_date.snack|오래 앉아 있어서 허리가 아파.|금방 일어나서 발은 하나도 안 아파.
a2.theme_park_date.photos|인형 탈 안은 시원해서 일하기 편하겠다.|저 직원은 오늘 일을 쉬는 게 분명해.
a2.theme_park_date.waterqueue|바지가 하나도 안 젖었어. 다행이다.|바지가 젖었어. 오늘 안에는 안 마를 거야.
b1.weather.season|이런 날씨엔 산책하기 어렵겠죠.|어제는 산책하기 딱 좋은 날씨였죠.
b1.mood.day|내일은 하루를 어떻게 보내실 거예요?|오늘 하루 종일 어디 계셨어요?
b1.weekend.rest|이번 한 번만 쉬는 날을 바꿀까요?|보통 일하는 날에는 몇 시에 출근하세요?
b1.food.recommend|요즘 피하고 싶은 음식 있어요?|다음 주에 먹어 보고 싶은 음식 있어요?
b1.daily.rhythm|아침 커피가 맛없어서 하루 시작부터 아쉽네요.|아침에 커피를 못 마셔서 이제 마시려고요.
b1.screen.recommend|요즘 드라마를 어디서 촬영하나요?|요즘 드라마 보는 시간을 줄이셨어요?
b1.music.listening|음악을 주로 언제 들으세요?|음악 장르는 모두 똑같이 좋아하세요?
b1.hobby.afterwork|퇴근할 때는 주로 어떤 교통편을 쓰세요?|출근 전에는 주로 어떤 일을 준비하세요?
b1.travel.experience|가장 저렴했던 여행지는 어디예요?|다음에 꼭 가야 하는 여행지는 어디예요?
b1.work_study.working|일하면서 가장 피곤할 때가 언제예요?|일하면서 보통 몇 시에 쉬세요?
b1.work_study.coordination|회의 시간이 그대로인데 장소를 바꿔도 될까요?|회의가 취소됐는데 다음 주에 새로 잡을까요?
b1.family.contact|가족과 같이 살고 계세요?|가족에게 먼저 선물을 보내는 편이세요?
b1.health.habits|건강 때문에 운동을 모두 그만두셨어요?|운동할 때 주로 어떤 옷을 입으세요?
b1.kpop.favorites|요즘 어떤 그룹이 새로 데뷔했어요?|요즘 어떤 그룹의 춤을 연습해요?
b1.dating.gettingtoknow|지금 만나는 사람과 어디서 만났어요?|이상형을 만나면 언제 결혼할 거예요?
b1.interview.prepare|면접 결과를 많이 기다렸어요?|면접은 이미 다 끝났어요?
b1.job_hunting.requirements|다음 주 면접 장소가 어디예요?|취업하면 첫 월급은 어디에 쓸 거예요?
b1.moving.settling|새 집에는 언제 이사할 거예요?|예전에 살던 집은 얼마나 컸어요?
b1.hospital.symptoms|지금 얼마나 아프세요?|어디가 제일 아프세요?
b1.transport.commute|이 버스가 시청역에서 출발하는지 아세요?|시청역에서 버스가 몇 시에 끊기는지 아세요?
b1.shopping.purchase|이 상품은 포장이나 배송이 가능한가요?|이 상품은 할인이나 적립이 가능한가요?
b1.shopping.repair|수리가 오늘 안에 반드시 끝나는지 확인할 수 있을까요?|수리 기사님이 지난번에 언제 왔는지 알 수 있을까요?
b1.phone.availability|지금 꼭 통화해야 하니 나중으로 미루지 말아 주세요.|지금 통화가 끝났으니 앞으로는 연락하지 않을게요.
b1.phone.coordination|담당자분이 오실 때까지 확인하지 말아 주세요.|담당자분 대신 제가 확인했으니 다시 보지 않으셔도 돼요.
b1.emergency.preparedness|지갑을 찾았는데 신고를 취소해야 하나요?|지갑을 새로 사려면 어디에 가야 하나요?
b1.partner_family.privacy|결혼 날짜가 정해졌는데 언제 알려 드릴까요?|결혼 계획을 물어보시면 왜 화를 내시는 걸까요?
b1.partner_family.voice|현우가 계속 통역하면 제가 직접 말할 필요는 없어지겠죠?|현우가 통역을 안 해서 제가 이미 모든 말을 잘 전달했어요.
b1.partner_family.arrange|방 배정은 이미 끝났으니 그대로 따라 주세요.|같은 방을 쓰실 분은 몇 시에 도착하시나요?
b1.partner_family.reflection|오늘 제가 한 실수는 다시는 이야기하지 말아 줄래요?|다음 명절에 무슨 음식을 할지 지금 정해 줄래요?
b1.theme_park_date.arrival|날씨가 너무 나빠서 놀이공원에 오기 힘든 날이야.|날씨가 좋아질 때까지 놀이공원에 가지 말자.
b1.theme_park_date.thrill|난 롤러코스터가 내려갈 때 나는 비명 소리가 싫어.|롤러코스터가 올라갈 때는 아무 소리도 안 나서 좋아.
b1.theme_park_date.afterride|우리 사진은 너무 평범해서 하나도 안 웃겨.|내 표정은 잘 나왔는데 사진이 너무 어둡게 찍혔다.
'''

SCENE_OPTIONS += '''
b2.weather.precautions|요즘 일교차가 작아서 감기 걱정은 전혀 없더라고요.|요즘 일교차가 큰데도 저는 별다른 변화를 못 느끼겠어요.
b2.mood.feelings|요즘 너무 한가해서 시간이 안 가는 것 같아요.|요즘 바쁘기는 해도 시간이 늘 남아서 지루해요.
b2.mood.reading|이 글을 읽는 데 시간이 얼마나 걸렸어요?|이 글에서 가장 먼저 고쳐야 할 문장은 무엇이었어요?
b2.weekend.plans|주말 약속을 모두 취소하고 꼭 같이 나가야 해요.|주말에 이미 같이 나갔으니 다음에는 혼자 갈게요.
b2.food.eatingout|제가 정한 맛집으로 다음에 꼭 같이 오셔야 해요.|가보고 싶은 맛집이 있어도 이번에는 따로 가요.
b2.daily.overload|출근길이 한산해져서 예전보다 늦게 나서게 돼요.|출근 시간이 바뀌어서 길이 더 막히게 된 것 같아요.
b2.daily.decisions|중요한 결정은 이미 끝났는데 결과에 만족하세요?|중요한 결정을 남에게 맡기면 책임도 없어질까요?
b2.daily.sharedspace|세탁기 시간이 겹쳤으니 이번에는 제가 먼저 쓰겠습니다.|공용 세탁기를 언제 샀는지 확인해 주실 수 있을까요?
b2.daily.settling|새로 이사 온 분들에게 가장 필요할 거라고 우리가 예상한 정보는 뭐였어요?|새로 이사 온 분들이 가장 늦게 제출한 서류가 뭐였어요?
b2.daily.access|언어 시험 점수만 높으면 사회 통합은 모두 성공한 거겠죠?|사회 통합과 관계없이 시험 문항 수만 줄여 볼까요?
b2.screen.watching|요즘 볼 만한 게 너무 많아서 추천은 필요 없어요.|추천해 주신 작품은 다 봤는데 줄거리를 다시 알려 주실래요?
b2.screen.language|이 표현은 누구에게나 편하니 이유를 따져 볼 필요가 없어요.|이 표현이 불편하다는 의견은 그냥 넘겨도 될까요?
b2.screen.sharing|제목이 자극적이니 내용은 확인하지 말고 바로 공유할까요?|내용이 충분히 확인됐으니 제목만 더 자극적으로 바꿀까요?
b2.music.routine|일할 때 음악을 들으면 오히려 집중이 흐트러지는 편이에요.|집중이 필요한 일을 마친 뒤에 음악을 듣는 편이에요.
b2.hobby.balance|스트레스를 받을 때는 보통 어떤 일을 미루게 되세요?|요즘 어떤 일 때문에 스트레스를 가장 많이 받으세요?
b2.travel.memories|시간이 생겨도 다시는 가고 싶지 않은 나라가 있어요.|가보고 싶은 나라는 이미 이번 여행에서 모두 다녀왔어요.
b2.work_study.balance|요즘 일이 줄어서 여유롭지만 배울 게 하나도 없어요.|요즘 새로 배우는 건 많은데 일이 별로 없어서 한가해요.
b2.work_study.meeting|회의가 주제를 벗어나도 끝날 때까지 그대로 두는 게 낫겠죠?|회의가 예정대로 끝났는데 참석자 수를 어떻게 늘릴까요?
b2.family.distance|멀리 떨어져 사니 가족의 소중함을 오히려 덜 느끼게 됐어요.|멀리 떨어져 살아도 가족과 연락하는 횟수는 그대로예요.
b2.health.body|운동을 시작했지만 컨디션은 더 나빠진 게 확실해요.|컨디션이 좋아지면 다음 달부터 운동을 시작하려고 해요.
b2.kpop.participation|컴백 무대는 관심 없어서 음악방송도 안 보게 돼요.|컴백 무대는 나중에 따로 보고 음악방송은 챙겨 보지 않아요.
b2.dating.timing|썸 탈 때보다는 사귀기 시작한 뒤가 더 설레는 것 같아요.|서로 마음을 확인하기 전에는 오히려 불안한 편이에요.
b2.interview.presentation|편안한 면접이라 긴장이 전혀 되지 않았어요.|면접이 끝나고 합격한 뒤에야 처음 긴장됐어요.
b2.job_hunting.experience|서류는 계속 떨어지는데 면접만 보면 꼭 합격해요.|서류와 면접에 모두 합격해서 입사 날짜만 기다려요.
b2.job_hunting.systems|그 회사는 AI 선별 결과가 나온 뒤 면접 날짜만 알려 줘요?|그 회사는 지원자가 AI를 썼는지만 확인해요?
b2.moving.costs|이사 전에 다 정리해서 이제 남은 일이 하나도 없어요.|아직 이사 전인데 짐 정리보다 새집 계약이 더 걱정이에요.
b2.hospital.waiting|환절기인데도 병원에 사람이 거의 없더라고요.|요즘 병원에 사람이 많다는데 저는 아직 가보지 못했어요.
b2.transport.timing|이 열차가 공항까지 가장 싼 경로인지 확인해 주시겠습니까?|이 열차가 공항에서 출발하는 마지막 열차인지 확인해 주시겠습니까?
b2.transport.housingtradeoff|그 집은 월세를 어느 날짜에 내야 해요?|그 집은 월세에 모든 비용이 포함된 게 확실하죠?
b2.shopping.terms|구매 조건은 기록 없이 전화로만 설명해 주실 수 있을까요?|구매 조건과 관계없이 영수증만 다시 보내 주실 수 있을까요?
b2.shopping.defect|제품에 결함이 없다는 검사 결과를 서면으로 보내 주시겠습니까?|담당 부서의 검토가 끝났으니 결과를 설명해 주시겠습니까?
b2.phone.calltime|지금 통화가 어려워도 이 시간에 반드시 답해 주셔야 합니다.|지금 제가 통화하기 어려우니 나중에 다시 연락드리겠습니다.
b2.phone.complaint|아직 접수하지 않은 민원을 전화로 처음 설명드리겠습니다.|접수된 민원의 처리 현황은 서면으로 남기지 말아 주십시오.
b2.emergency.information|긴급한 상황은 아니니 도움을 받을 부서로 연결하지 않으셔도 됩니다.|담당 부서와 이미 연결됐으니 이제 도움 요청을 취소하겠습니다.
b2.partner_family.schedule|올해는 한쪽 집에만 가기로 했으니 일정은 더 나누지 맙시다.|시댁과 친정이 같은 지역에 사는지 먼저 주소만 확인할까요?
b2.partner_family.etiquette|호칭을 잘못 써도 그냥 넘어가 주시겠어요?|어떤 호칭을 쓰실지는 제가 대신 정해 드려도 될까요?
b2.partner_family.labor|용돈은 보통 어느 은행으로 보내 드려요?|용돈은 명절에만 드리는 편인가요, 아니면 매달 드리나요?
b2.partner_family.boundaries|이미 거절한 뒤로 사이가 어색한데 먼저 사과하는 게 좋을까요?|이번 부탁은 받아들이려고 하는데 어떻게 답하면 좋을까요?
b2.theme_park_date.preferences|너도 유령의 집을 좋아해서 결국 둘이 즐겁게 다녀왔지.|나는 유령의 집이 싫었는데 네가 억지로 데려가서 결국 들어갔지.
b2.theme_park_date.belongings|안녕하세요. 갈색 지갑을 주웠는데 분실물로 맡길 수 있을까요?|안녕하세요. 갈색 지갑을 새로 사고 싶은데 기념품점에 있나요?
b2.theme_park_date.afterwards|소리를 전혀 지르지 않아서 목은 편한데 스트레스가 더 쌓였어.|오늘은 소리를 많이 질렀는데 목은 괜찮고 스트레스는 그대로야.
c1.weather.coverage|폭염 대책을 시행한 지역의 평균 기온은 지난해보다 낮아졌나요?|폭염 대책이 시행된 기간을 평균 기온 자료로 확인할 수 있을까요?
c1.mood.responsibility|번아웃 설문을 지난해와 같은 달에 실시했나요?|업무량보다 통제감이 번아웃에 더 큰 영향을 미쳤다는 결과인가요?
c1.weekend.access|주말 행사를 유료로 바꾸면 참여 인원은 얼마나 줄어들까요?|주말 행사에 참여한 사람들이 무료 입장을 선택 이유로 꼽았나요?
c1.food.definition|외식 물가 지수에서 배달비와 최소 주문 금액을 제외한 이유가 나와 있나요?|배달비와 최소 주문 금액의 변화가 주문량에 미친 영향도 조사했나요?
c1.daily.access|새 안내 방식을 도입하는 데 든 비용은 어떻게 계산할까요?|새 안내 방식의 접근성을 평가할 일정은 언제 확정할까요?
c1.daily.uncertainty|확정된 내용이 적으니 첫 공지는 조금 더 확인한 뒤 내는 게 어떨까요?|첫 공지가 나온 뒤에는 누가 추가 질문을 받을까요?
c1.daily.continuity|좋은 취지의 행사가 처음 시작된 계기는 무엇이었을까요?|이번 행사를 한 번으로 마무리한다면 어떤 평가 자료를 남겨야 할까요?
c1.daily.housing|평균 월세가 안정적이라는 말은 신규 계약만 따로 조사한 결과인가요?|신규 계약의 월세가 기존 계약보다 높았는지도 비교했어요?
c1.daily.settlement|인력이 부족한 지역에서 자격 인정 상담을 받은 사람은 얼마나 돼요?|자격 인정 상담을 확대하면 인력 부족이 얼마나 줄어들까요?
c1.screen.evidence|그 영상에 소개된 연구는 표본을 어떤 방식으로 모집했어요?|그 영상의 조회수가 연구 결과 발표 뒤에 얼마나 늘었어요?
c1.screen.ai|AI로 만든 콘텐츠라는 표시를 어디에 넣는 게 좋을까요?|AI로 만든 콘텐츠라는 표시가 이용자의 신뢰도에 영향을 주었나요?
c1.music.metrics|스트리밍 순위를 청취 취향 조사에 반영하면 결과가 얼마나 달라지나요?|스트리밍 순위가 바뀐 뒤 청취 취향도 달라졌나요?
c1.hobby.limits|게임 시간 제한이 효과를 내려면 어느 정도로 설정해야 할까요?|게임 시간 제한을 도입하게 된 근거 자료를 보신 적 있어요?
c1.travel.impact|지역 경제가 성장해서 관광객 수가 늘었다고 볼 수 있을까요?|관광객 수가 늘어난 지역의 경제 효과를 어떤 지표로 비교했나요?
c1.work_study.evidence|가설을 뒷받침하는 자료를 더 모으려면 어떤 조사가 필요할까요?|이 결과가 가설과 어긋나는 원인을 지금 논의해도 될까요?
c1.work_study.reporting|연구의 한계를 발표 자료의 어느 부분에 넣으면 좋을까요?|발표 시간이 부족한데 연구 결과를 어디까지 요약해야 할까요?
c1.work_study.cost|유지비는 낮지만 설치비가 높은 장비를 골라도 될까요?|설치비와 유지비를 모두 낮추려면 장비 구성을 어떻게 바꿀까요?
c1.work_study.ai|AI 도입 뒤 탈락률을 줄이기 위해 선별 속도를 낮췄어요?|AI 도입 뒤 어떤 지원자들의 선별 시간이 더 길어졌는지 살펴봤어요?
c1.family.care|돌봄 지원의 이용률을 높일 방법을 신청자에게 물었나요?|돌봄 지원을 신청하지 않은 사람들의 사유도 조사했나요?
c1.health.evidence|제 개인 경험이 연구 결과와 일치할 때도 따로 밝혀야 할까요?|연구 결과와 다른 개인 경험은 어떤 방법으로 조사하면 좋을까요?
c1.kpop.labor|그 계정의 번역은 몇 분이서 동시에 검토하세요?|그 계정에서는 번역 담당자를 얼마나 자주 바꾸세요?
c1.kpop.reach|조회수가 높아진 뒤 추천 화면에 더 오래 노출됐는지 확인해야 해요.|추천 화면 노출이 줄어든 뒤에도 조회수가 유지되는지 먼저 살펴봐요.
c1.dating.safety|그 앱은 신고하면 접수됐다는 안내를 바로 보내 주나요?|그 앱은 신고 결과에 이의를 제기할 방법도 알려 주나요?
c1.interview.assessment|면접 평가표의 문화 적합성은 전체 점수에서 얼마나 비중을 차지하나요?|문화 적합성 평가에서 평가자 사이의 점수 차이를 어떻게 조정하나요?
c1.job_hunting.screening|자동 선별의 정확도가 높다는 발표에 집단별 지원자 비율도 포함됐나요?|자동 선별에서 집단별 오류가 생긴 원인까지 분석했나요?
c1.moving.data|평균 월세 수치에 신규 계약만 들어가 있었어요?|신규 계약의 월세 수치는 어느 기간의 자료와 비교했어요?
c1.hospital.access|진료과별 예약 대기 시간을 앞으로 공개할 계획이 있나요?|예약 대기 시간을 줄인 진료과에는 어떤 지원을 했나요?
c1.transport.access|계단 이용이 어려운 분께 엘리베이터 수리 일정을 어떻게 설명해야 할까요?|엘리베이터가 정상 운행 중인데도 계단 이용을 권할 이유가 있을까요?
c1.shopping.claims|친환경 표시를 얻는 데 든 검증 비용이 공개돼 있나요?|친환경 표시의 기준을 바꿀 때 어느 기관에 문의해야 하나요?
c1.phone.transparency|요금제 추천을 받은 뒤 사용량이 달라졌는지도 확인했나요?|판매 수수료를 제외한 요금제 가격부터 비교해 볼까요?
c1.emergency.warnings|재난 대피 안내가 이동이 어려운 사람에게도 전달됐나요?|이동이 어려운 사람을 위한 대피 안내를 누가 작성했나요?
c1.partner_family.identity|“우리 며느리”라는 호칭을 들으면 특정 역할보다 소속감이 더 크게 느껴져요.|“우리 며느리”라는 호칭 대신 제 이름을 불러 주셨으면 좋겠어요.
c1.partner_family.fairness|명절 준비를 더 공평하게 나누려면 어떤 일을 줄여야 할까요?|명절에 눈에 보이는 일만 비교하면 누가 가장 많은 일을 했을까요?
c1.theme_park_date.return|오늘은 이 놀이기구를 운행하지 않는다고 직원이 알려 줬어. 다음에 타면 되지.|이 놀이기구는 운행하는 것 같은데 오늘은 내가 타고 싶지 않네.
c1.theme_park_date.uncertainty|바닥에 떨어진 동전을 모으면 직원들 커피값은 나오겠어. 안내 데스크에 모아 줘도 되는지 물어볼까?|저 동전이 누구 것인지 모르겠네. 분실물로 신고하는 게 좋을까?
c1.theme_park_date.reflection|놀이공원에 오면 스트레스가 풀리기는 하는데 왜 그런지는 잘 모르겠어.|놀이공원에서는 크게 소리치기보다 조용히 풍경을 볼 때 마음이 편해지는 것 같아.
'''

SCENE_OPTIONS += '''
c2.weather.framing|기후 적응에 성공한 지역에서는 손실 규모가 얼마나 줄었나요?|기후 적응의 성공 기준을 정할 때 어떤 지역을 비교 대상으로 삼았나요?
c2.mood.empathy|상대의 선택이 바뀐 이유를 언제 알게 됐나요?|상대의 선택에 동의하지 않는 이유를 어떻게 설명하면 좋을까요?
c2.mood.housing|월세가 안정됐다는 결론을 기존 계약에만 한정해서 내렸어요?|기존 계약과 신규 계약의 차이가 월세 안정에 어떤 영향을 주었어요?
c2.weekend.costs|주말 노동을 거절한 사람에게 실제로 어떤 불이익이 있었나요?|주말 노동을 자율적으로 선택한 사람의 비용은 어떻게 보상하나요?
c2.food.assumptions|합리적인 가격을 정할 때 소득과 시간 비용에 어떤 비중을 두었나요?|같은 소득이라도 시간 비용에 따라 가격 평가가 얼마나 달라지나요?
c2.daily.fairness|절차가 공정했더라도 결과가 나쁘면 그 결정을 다시 검토해야 할까요?|결과가 좋은 결정의 절차를 사후에 개선할 방법은 무엇일까요?
c2.daily.appeal|자동 심사 결과에 이의를 제기한 사람에게 처리 결과를 어떻게 설명해야 할까요?|자동 심사 결과에 이의를 제기하려는 사람은 어떤 자료를 먼저 준비해야 할까요?
c2.daily.autonomy|감시가 실제로 안전을 높였는지는 어떤 지표로 판단할 수 있을까요?|감시 범위를 정한 뒤 그 기준을 누구에게 설명해야 할까요?
c2.daily.accountability|AI가 틀렸을 때 회사와 공급업체의 대응 속도는 어떻게 비교해요?|AI 오류에 대해 회사가 이미 답했다면 공급업체에도 같은 설명을 요구해야 해요?
c2.daily.framing|통합에 성공한 뒤 취업률이 높아졌다는 해석에는 어떤 근거가 있나요?|통합의 성공을 취업률 외의 지표로 평가하려면 어떤 자료가 더 필요할까요?
c2.screen.context|같은 사건을 다룬 두 기사의 사실관계가 다른지 어떻게 확인할까요?|두 기사가 다르게 느껴진다는 독자 반응을 어떤 방식으로 조사했나요?
c2.music.power|플랫폼의 추천 권력이 새로운 음악의 발견에 어떤 도움을 주나요?|발견 가능성을 높이려면 플랫폼의 추천 기준을 어떻게 바꿔야 할까요?
c2.hobby.sanctions|계정이 자동으로 정지된 뒤 이의를 제기할 기한은 얼마나 되나요?|자동 계정 정지의 사유를 확인하려면 어떤 자료를 제출해야 하나요?
c2.travel.limits|관광지 수용력을 넘었을 때 주민 생활권에 미친 영향을 따로 조사했나요?|주민 생활권을 고려해 관광지 수용력을 다시 정할 계획이 있나요?
c2.work_study.dissent|다수안이 채택된 이유를 회의록에 어디까지 남겨야 할까요?|소수 의견을 회의록에 남긴 뒤 다음 회의에서 다시 표결해야 할까요?
c2.work_study.interpretation|결말을 열어 둔 작품에서 어떤 해석이 가장 설득력 있다고 봐야 할까요?|작가가 결말을 열어 둔 이유는 어떤 자료로 확인할 수 있을까요?
c2.work_study.automation|자동 결정의 근거가 이미 기록돼 있다면 나중에 어떤 절차로 열람할 수 있을까요?|자동 결정이 이루어진 뒤에는 기록을 어느 기간까지 보관해야 할까요?
c2.work_study.policy|그 기사에서 통합 성공을 측정한 지표는 누가 정했어요?|그 기사에 나온 통합 정책의 효과는 언제부터 나타났어요?
c2.work_study.forms_of_address|새 팀에서는 서로의 직함을 어디에서 확인할 수 있을까요?|새 팀에서는 서로를 부르는 방식을 이미 정해 두었나요?
c2.family.responsibility|저출생을 국가 경쟁력 위기로 설명하면 어떤 정책이 우선될까요?|저출생 담론에서 개인의 삶을 목적 그 자체로 다룬 사례는 무엇인가요?
c2.health.classification|건강 앱의 위험군 분류에 이의를 제기하면 어떤 근거를 확인할 수 있나요?|건강 앱의 위험군 분류를 검토하는 사람은 어떤 전문성을 갖춰야 하나요?
c2.kpop.norms|그 표현이 왜 문제인지 공동체 밖에서도 설명된 적 있어요?|그 표현의 문제를 공동체 안에서 누가 먼저 제기했어요?
c2.kpop.boundaries|그 발표에서 진짜 팬의 기준은 어떤 참여 방식으로 구체화됐어요?|그 발표에서 정한 진짜 팬의 기준에 누가 이의를 제기했어요?
c2.dating.perspective|그 이야기를 다른 사람 입장에서 다시 정리하면 어떤 점이 달라질까요?|그 이야기에서 빠진 사람의 입장을 어떻게 확인할 수 있을까요?
c2.interview.bias|잠재력 평가에서 평가자와 비슷한 지원자가 높은 점수를 받은 이유를 어떻게 설명하나요?|평가자의 선호를 배제하려면 잠재력이라는 기준을 없애야 할까요?
c2.job_hunting.accountability|보조 도구라고 부르는 자동 결정의 처리 속도도 달라졌나요?|자동 결정의 책임을 보조 도구 공급업체에만 맡겨도 될까요?
c2.moving.affordability|감당 가능한 집을 정의할 때 지출 항목별 비중은 어떻게 정했나요?|감당 가능한 집으로 분류된 뒤에도 가구의 지출 구조를 다시 조사했나요?
c2.hospital.consent|진료 우선순위 알고리즘에 오류가 났을 때 병원은 어떤 자료를 공급자에게 요청하나요?|진료 우선순위 알고리즘의 오류를 줄이기 위해 병원과 공급자는 어떤 검증을 하나요?
c2.transport.distribution|혼잡 요금이 이동 선택권이 많은 사람의 이동량을 얼마나 줄이나요?|이동 대안이 적은 사람에게 혼잡 요금을 돌려주면 어떤 효과가 있나요?
c2.shopping.choice|개인화 가격이 맞춤 혜택인지 판단하려면 어떤 비교 기준이 필요할까요?|개인화 가격을 같은 가격으로 바꾸면 고객의 혜택도 줄어들까요?
c2.phone.remedy|자동 계산된 요금에 이의를 제기한 뒤 재검토 결과는 어떻게 전달되나요?|사람이 다시 검토한 요금에 이의를 제기하면 자동으로 재계산하나요?
c2.phone.appeal_requirements|이의 신청에 필요한 자료를 언제까지 내야 하는지 안내받을 수 있을까요?|이의 신청을 한 뒤 결과를 어떻게 확인하는지 안내받을 수 있을까요?
c2.emergency.power|비상 권한의 종료 조건을 정한 뒤에도 예외가 계속 적용되는 이유는 무엇인가요?|상시 제도로 바뀐 비상 권한을 종료하려면 어떤 조건이 필요할까요?
c2.partner_family.decisions|결정을 내린 사람이 직접 말로 옮기는 편이 더 낫다고 보세요?|결정을 전달하는 사람도 결정 과정에 참여하는지 확인해 볼까요?
c2.partner_family.authorship|가족 안에서 제 역할이 바뀌면 저를 기억하는 방식도 달라질까요?|제 이름으로 불릴 때와 역할로 불릴 때 어느 쪽이 더 편할까요?
c2.theme_park_date.sharedjoy|사람들이 즐거워 보이기는 하는데, 내가 왜 이곳을 좋아하는지는 아직 잘 모르겠어.|사람들이 웃고 신나 보이는 건 오늘 행사가 특별해서인 것 같아. 평소에도 이런지는 궁금하네.
c2.theme_park_date.anticipation|다시 타고 싶은 건 공포가 끝난 뒤의 해방감보다 공포를 느끼는 순간 자체가 좋아서일지도 모르겠어.|다시 타고 싶은 건 무서움을 즐겨서라기보다 이번에는 덜 무서울지 확인하고 싶어서인 것 같아.
c2.theme_park_date.sharedmemory|유령의 집은 혼자 다녀올 걸 그랬어. 각자 하고 싶은 걸 충분히 즐기는 것도 데이트에 중요하니까.|같이 즐길 수 있는 걸 골랐는데도 유령의 집을 포기한 아쉬움이 커서, 오늘 선택에는 아직 만족하지 못하겠어.
'''

# These are semantic neighbors, not alternatives judged wrong merely because of
# wording. Do not put members of one cluster into the same choice question.
EQUIVALENT = [
    {'smalltalk_a1_0042', 'smalltalk_a1_0089'},
    {'smalltalk_c1_0033', 'smalltalk_c1_0041', 'smalltalk_c1_0062'},
    {'smalltalk_c2_0041', 'smalltalk_c2_0062'},
    {'smalltalk_b1_0006', 'smalltalk_b1_0018', 'smalltalk_b2_0006'},
    {'smalltalk_b1_0041', 'smalltalk_b2_0041', 'smalltalk_b2_0100'},
    {'smalltalk_c1_0040', 'smalltalk_c1_0044'},
    {'smalltalk_c2_0039', 'smalltalk_c2_0044'},
    {'smalltalk_a1_0009', 'smalltalk_a2_0008', 'smalltalk_b1_0008'},
    {'smalltalk_a1_0004', 'smalltalk_b1_0003'},
    {'smalltalk_a2_0007', 'smalltalk_b1_0007'},
    {'smalltalk_a2_0027', 'smalltalk_b1_0027'},
    {'smalltalk_a1_0054', 'smalltalk_b2_0043'},
]

NEIGHBORS = [
    {'weather', 'travel', 'weekend', 'transport'},
    {'mood', 'health', 'hospital', 'daily'},
    {'food', 'shopping'},
    {'screen', 'music', 'kpop', 'hobby'},
    {'family', 'partner_family', 'dating'},
    {'work_study', 'job_hunting', 'interview', 'phone'},
    {'moving', 'daily', 'shopping', 'transport'},
    {'emergency', 'hospital', 'transport', 'phone'},
    {'theme_park_date', 'travel', 'weekend'},
]

# Approved source corrections, also asserted below to prevent source/catalog drift.
# These retain uncertainty/force where the former translation weakened it.
SOURCE_TRANSLATION_CORRECTIONS = {
    'smalltalk_a1_0003': {'de': 'Ich bin heute gut gelaunt.'},
    'smalltalk_c1_0005': {
        'de': 'Der Aufzug ist außer Betrieb. Welche Alternative sollten wir jemandem nennen, dem Treppensteigen schwerfällt?',
        'en': 'The elevator is out of order. What alternative should we suggest to someone who has difficulty using the stairs?',
    },
    'smalltalk_c2_0049': {
        'de': 'Wessen Einkommen und Zeitkosten setzt ein als angemessen bezeichneter Preis voraus?',
        'en': 'Whose income and time costs does a price described as reasonable assume?',
    },
    'smalltalk_c2_0067': {
        'de': 'Verschwindet die Möglichkeit von Diskriminierung, wenn personalisierte Preise als maßgeschneiderte Vorteile bezeichnet werden?',
        'en': 'Does the possibility of discrimination disappear when personalized pricing is called a tailored benefit?',
    },
    'smalltalk_c2_0077': {
        'en': 'Thinking it over, I feel I can understand why people like coming to amusement parks. There is laughter everywhere, and everyone looks excited and happy.',
    },
}

def meaning(p):
    for lang, expected in SOURCE_TRANSLATION_CORRECTIONS.get(p['id'], {}).items():
        assert p[lang] == expected, f'Source correction was lost: {p["id"]}.{lang}'
    return {lang: p[lang] for lang in ('ko', 'de', 'en')}

def same_meaning(a, b):
    if a['ko'] == b['ko'] or any({a['id'], b['id']} <= group for group in EQUIVALENT):
        return True
    # A conservative lexical guard supplements the editorial equivalence list.
    return any(difflib.SequenceMatcher(None, a[k], b[k]).ratio() > .73 for k in ('ko', 'de', 'en'))

def near_topic(a, b):
    return a == b or any({a, b} <= group for group in NEIGHBORS)

def alternatives(p, phrases, excluded=()):
    """Rank reviewed source contrasts; never turn free paraphrases into errors.

    The question asks for the meaning of the whole quoted utterance, not for any
    conversationally possible reply. Thus other true statements remain distinct
    meanings; source relationshipContext has no role in answer selection.
    """
    levels = list(CAP)
    candidates = []
    for candidate in phrases:
        if candidate['id'] == p['id'] or candidate['id'] in excluded:
            continue
        if not near_topic(p['category'], candidate['category']):
            continue
        distance = abs(levels.index(p['level']) - levels.index(candidate['level']))
        if distance > 1:
            continue
        if not .35 <= len(candidate['ko']) / len(p['ko']) <= 2.8:
            continue
        if same_meaning(p, candidate):
            continue
        lexical = difflib.SequenceMatcher(None, p['ko'], candidate['ko']).ratio()
        score = (5 * (p['category'] == candidate['category']) + 5 * (distance == 0)
                 + 3 * (p['ko'].endswith('?') == candidate['ko'].endswith('?')) + lexical)
        candidates.append((-score, candidate['id'], candidate))
    selected = []
    for _, _, candidate in sorted(candidates):
        if all(not same_meaning(candidate, other) for other in selected):
            selected.append(candidate)
        if len(selected) == 2:
            return selected
    raise ValueError(f'Need two distinct topical contrasts for {p["id"]}')

# At higher levels, selected questions test an inference or pragmatic distinction
# directly instead of merely matching a translation. Each contrast is authored.
# source ID | prompt | answer | distractor | distractor | explanation (KO~DE~EN)
NUANCE = '''
smalltalk_a1_0001|밖에서 함께 하늘을 보며 한 말이에요. 무엇을 하고 있나요?~Zwei Personen schauen draußen in den Himmel. Was macht die Person mit dieser Bemerkung?~Two people are outside looking at the sky. What is the speaker doing?|지금 날씨가 좋다는 느낌을 나눠요.~Sie sagt, wie schön sie das Wetter gerade findet.~They share how nice they find the weather right now.|오늘 날씨가 어떨지 물어요.~Sie fragt, wie das Wetter heute wird.~They ask what the weather will be like today.|어제 날씨가 좋았다고 이야기해요.~Sie erzählt, dass das Wetter gestern schön war.~They say the weather was nice yesterday.|‘좋네요’는 지금 보고 느낀 것을 말해요. 예보를 묻거나 어제를 떠올리는 말이 아니에요.~Mit 좋네요 äußert die Person einen aktuellen Eindruck. Sie fragt weder nach der Vorhersage noch spricht sie über gestern.~좋네요 expresses a present impression. The speaker neither asks for a forecast nor talks about yesterday.
smalltalk_a1_0072|식사 뒤 이 말을 한 사람은 무엇을 하나요?~Was tut die Person mit diesem Satz nach dem Essen?~What is the speaker doing by saying this after the meal?|자기가 설거지를 맡겠다고 해요.~Sie bietet an, den Abwasch zu übernehmen.~They offer to do the dishes.|상대에게 설거지를 부탁해요.~Sie bittet ihr Gegenüber, den Abwasch zu machen.~They ask the other person to do the dishes.|설거지를 다 했다고 알려요.~Sie sagt, dass sie schon abgewaschen hat.~They say they have already done the dishes.|‘제가 할게요’는 내가 하겠다고 나서는 말이에요. 부탁도, 끝난 일을 알리는 말도 아니에요.~제가 할게요 heißt, dass die Person die Aufgabe selbst übernimmt. Sie bittet niemanden darum und meldet auch keinen Abschluss.~제가 할게요 means the speaker volunteers to do it. They neither ask someone else nor report that it is done.
smalltalk_a2_0003|주말 이야기를 하다가 이 말을 했어요. 어떤 대답을 기다리나요?~Im Gespräch über das Wochenende fällt dieser Satz. Worauf möchte die Person eine Antwort?~The weekend comes up in conversation. What does the speaker want an answer to?|상대도 함께 산책하고 싶은지요.~Ob ihr Gegenüber mit ihr spazieren gehen möchte.~Whether the other person would like to go for a walk together.|상대가 주말마다 어디서 산책하는지요.~Wo ihr Gegenüber am Wochenende gewöhnlich spazieren geht.~Where the other person usually takes walks on weekends.|상대가 지난 주말에도 함께 걸었는지요.~Ob ihr Gegenüber letztes Wochenende auch dabei war.~Whether the other person joined the walk last weekend.|‘이번 주말에 같이 … 할까요?’는 앞으로 함께 할 일을 제안해요. 습관이나 지난 일을 묻는 말과 구별하세요.~이번 주말에 같이 … 할까요? ist ein Vorschlag für das kommende Wochenende. Gewohnheiten oder vergangene Spaziergänge stehen nicht zur Debatte.~이번 주말에 같이 … 할까요? proposes doing something together this coming weekend. It does not ask about habits or a past walk.
smalltalk_b1_0049|담당자가 자리를 비운 상황에서 상대에게 어떤 일을 부탁하나요?~Was soll das Gegenüber tun, solange die zuständige Person nicht da ist?~What is the listener asked to do while the person in charge is away?|담당자 대신 내용을 확인해 달라고 해요.~Es soll die Sache stellvertretend prüfen.~Check the matter on the absent person’s behalf.|담당자가 언제 돌아오는지 확인해 달라고 해요.~Es soll nachsehen, wann die zuständige Person wieder da ist.~Find out when the person in charge will return.|담당자가 돌아오면 확인해 달라고 전해 달래요.~Es soll die Bitte bei der Rückkehr an die zuständige Person weitergeben.~Pass on a request to check it once the person returns.|‘대신’은 지금 상대에게 확인을 맡긴다는 단서예요. 돌아올 시간이나 전할 메시지를 묻지 않아요.~대신 zeigt, dass das Gegenüber die Prüfung übernehmen soll. Weder die Rückkehrzeit noch das Überbringen einer Nachricht ist gefragt.~대신 asks the listener to step in. The speaker does not ask about a return time or request that a message be passed on.
smalltalk_b1_0051|오늘 안에 해야 하는 일은 무엇인가요?~Was soll noch heute geschehen?~What needs to happen by the end of today?|참석할지 답장을 보내는 일이에요.~Eine Rückmeldung geben, ob man teilnimmt.~Send a reply saying whether one will attend.|행사에 직접 참석하는 일이에요.~Selbst an der Veranstaltung teilnehmen.~Attend the event in person.|행사가 오늘 열리는지 확인하는 일이에요.~Nachsehen, ob die Veranstaltung heute stattfindet.~Check whether the event is taking place today.|‘오늘 안에’는 ‘회신해 주실 수 있을까요?’에 붙어요. 행사 날짜는 이 말에 나오지 않아요.~오늘 안에 bezieht sich auf die erbetene Rückmeldung. Wann die Veranstaltung stattfindet, bleibt offen.~오늘 안에 sets the deadline for the reply. The date of the event is left open.
smalltalk_b2_0005|교통 체증 때문에 일찍 나서는 사람에 관해 무엇을 알 수 있나요?~Was sagt die Person über das frühere Losgehen wegen des Staus?~What does the speaker say about leaving earlier because of the traffic?|자신이 요즘 평소보다 일찍 나서게 됐다고 돌아봐요.~Ihr ist aufgefallen, dass sie inzwischen früher als sonst losgeht.~They have noticed that they now leave earlier than they used to.|상대에게 내일부터 출근 시간을 앞당기라고 권해요.~Sie rät ihrem Gegenüber, ab morgen früher loszugehen.~They advise the listener to start leaving earlier tomorrow.|길이 막히기 전에 나서면 얼마나 걸릴지 물어요.~Sie fragt, wie lange sie vor Beginn des Staus brauchen würde.~They ask how long the trip would take if they left before traffic built up.|‘-게 되더라고요’는 달라진 자기 습관을 돌아보는 말이에요. 상대를 위한 조언이나 소요 시간에 관한 질문이 아니에요.~Mit -게 되더라고요 beschreibt die Person eine Veränderung, die sie an sich bemerkt hat. Sie gibt keinen Rat und fragt nicht nach der Fahrzeit.~With -게 되더라고요 the speaker looks back on a change in their own routine. They neither advise the listener nor ask about travel time.
smalltalk_b2_0119|유령의 집에 가지 않은 이유를 말할 때 ‘했잖아’는 어떤 역할을 하나요?~Welche Rolle spielt 했잖아 in der Erklärung, warum die beiden nicht ins Geisterhaus gingen?~What does 했잖아 contribute to the explanation for skipping the haunted house?|상대가 전에 밝힌 마음을 다시 떠올리게 해요.~Es erinnert das Gegenüber daran, was es zuvor selbst gesagt hat.~It reminds the listener of the preference they expressed earlier.|상대가 지금도 같은 생각인지 처음으로 물어요.~Es fragt erstmals, ob das Gegenüber im Moment noch so empfindet.~It asks for the first time whether the listener still feels that way.|상대의 마음을 다른 사람에게 전해 들었다고 해요.~Es kennzeichnet die Vorliebe als Information von einer dritten Person.~It presents the listener’s preference as something learned from a third person.|‘네가 … 싫다고 했잖아’는 상대가 직접 한 말을 함께 아는 이유로 꺼내요. 새로운 질문이나 다른 사람의 전언과는 달라요.~Mit 네가 … 싫다고 했잖아 greift die Person auf eine frühere Aussage des Gegenübers zurück, die beide kennen. Sie fragt nicht neu und beruft sich nicht auf Dritte.~네가 … 싫다고 했잖아 brings up the listener’s earlier words as a reason both people know. It neither asks anew nor cites a third party.
smalltalk_b2_0124|‘아직’과 뒤의 제안을 함께 보면 분실물에 관해 무엇을 알 수 있나요?~Was lässt sich aus 아직 und dem anschließenden Vorschlag über die Fundsache schließen?~What do 아직 and the suggestion that follows tell us about the lost item?|여기에는 지금까지 들어오지 않았고, 안내 데스크에 물어볼 수 있어요.~Hier wurde bisher nichts abgegeben. An der Parkinformation kann man noch nachfragen.~Nothing has been handed in here so far. The visitor can still ask at the park information desk.|공원 안내 데스크가 물건을 받았으니 거기서 찾아가면 돼요.~Die Parkinformation hat die Sache erhalten und man kann sie dort abholen.~The park information desk has received the item and it is ready to collect there.|안내 데스크에 물어본 결과 공원 어디에도 물건이 없었어요.~Die Nachfrage bei der Parkinformation hat ergeben, dass der Gegenstand im ganzen Park nicht aufgetaucht ist.~An inquiry with the information desk established that the item has not turned up anywhere in the park.|‘아직 … 없는데요’는 현재 이곳의 상황이고 ‘문의해 보시겠어요?’는 다음 행동의 제안이에요. 안내 데스크가 이미 확인했거나 물건을 받았다는 말은 없어요.~아직 … 없는데요 beschreibt den Stand hier vor Ort. 문의해 보시겠어요? schlägt eine Nachfrage vor. Die Information hat die Sache weder nachweislich erhalten noch bereits nachgesehen.~아직 … 없는데요 gives the current status here. 문의해 보시겠어요? suggests trying another desk. There is no report that the desk has already checked or received the item.
smalltalk_c1_0078|운행 여부에 대한 화자의 근거는 어떻게 표현되나요?~Wie stellt die Person ihr Wissen über den Betrieb dar?~How does the speaker present their knowledge about the ride's operation?|상황을 보고 운행하지 않는 듯하다고 추측해요.~Sie schließt aus der Situation, dass die Attraktion wohl nicht fährt.~They infer from the situation that the ride seems not to be running.|직원에게 들은 공식 발표를 인용해요.~Sie zitiert eine offizielle Mitteilung des Personals.~They quote an official announcement from staff.|직접 운행 중단을 결정했다고 말해요.~Sie sagt, sie habe die Stilllegung selbst beschlossen.~They say they personally decided to stop the ride.|‘-나 봐’는 여기서 추측을 나타내요. 직원에게 들었다거나 운행을 결정했다는 내용은 없어요.~Mit -나 봐 wird hier eine Vermutung ausgedrückt. Eine Auskunft des Personals oder eine eigene Entscheidung wird nicht genannt.~Here, -나 봐 marks an inference. The speaker does not mention being told by staff or deciding to close the ride.
smalltalk_c1_0080|크리스마스 마켓이 예쁘다는 정보는 어디서 왔나요?~Woher stammt die Aussage über den schönen Weihnachtsmarkt?~Where does the information about the Christmas market being beautiful come from?|다른 데서 들은 말을 전해요.~Die Person gibt etwas Gehörtes weiter.~The speaker passes on something they have heard.|화자가 직접 본 경험을 말해요.~Die Person berichtet von einem eigenen Besuch.~The speaker describes seeing it personally.|겨울에 예뻐질 거라는 예측만 해요.~Die Person sagt nur voraus, dass er im Winter schön werden wird.~The speaker only predicts that it will become beautiful in winter.|‘예쁘대’는 전언이고, 뒤의 말은 겨울에 다시 오자는 제안이에요. 직접 봤다고 단정하지 않아요.~예쁘대 kennzeichnet eine fremde Aussage. Danach folgt der Vorschlag, im Winter wiederzukommen; ein eigener Besuch wird nicht behauptet.~예쁘대 marks reported information, followed by an invitation to return in winter. It does not claim firsthand observation.
smalltalk_c1_0082|직원들 커피값 이야기는 어떤 기능을 하나요?~Welche Funktion hat die Bemerkung über Kaffee fürs Personal?~What is the function of the remark about coffee for the staff?|가정으로 웃음을 유도하고 농담이라고 밝혀요.~Eine hypothetische Bemerkung soll amüsieren und wird als Witz markiert.~It uses a hypothetical idea for humor and explicitly marks it as a joke.|동전을 모으겠다는 약속을 해요.~Die Person verspricht, die Münzen einzusammeln.~It promises to collect the coins.|동전이 직원들 소유라고 확인해요.~Die Person bestätigt, dass die Münzen dem Personal gehören.~It confirms that the coins belong to the staff.|‘모으면’이라는 가정과 ‘농담이야’가 있어요. 수집 계획이나 소유권 확인으로 읽으면 의미가 달라져요.~Die Bedingung 모으면 und die Kennzeichnung als Witz schließen eine feste Zusage oder Eigentumsfeststellung aus.~The conditional 모으면 and explicit joke marker make this neither a firm undertaking nor a statement of ownership.
smalltalk_c1_0083|앞자리에 대한 판단은 어떻게 열려 있나요?~Welche Möglichkeiten lässt die Person bei ihrer Einschätzung der ersten Reihe offen?~What possibilities does the speaker leave open about the front row?|잘 보이는 점이 더 무섭게도, 덜 무섭게도 느껴질 수 있어요.~Die freie Sicht könnte mehr oder weniger Angst auslösen.~The clear view could make it feel either more or less frightening.|앞자리는 반드시 더 무섭다고 결론 내려요.~Die erste Reihe wird eindeutig als beängstigender bewertet.~The speaker concludes that the front is definitely scarier.|잘 보이므로 두려움이 완전히 사라진다고 말해요.~Die freie Sicht beseitigt nach dieser Aussage jede Angst.~The speaker says the view removes fear completely.|두 개의 ‘-것 같기도’가 상반된 가능성을 함께 남겨요. 어느 쪽도 확정하지 않아요.~Die beiden Formulierungen mit -것 같기도 lassen gegensätzliche Möglichkeiten nebeneinander stehen.~The two -것 같기도 clauses keep contrasting possibilities open rather than settling on either.
smalltalk_c1_0085|스트레스가 풀리는 이유를 얼마나 확신하나요?~Wie sicher wird die Erklärung für den Stressabbau dargestellt?~How certain is the explanation for stress relief?|크게 웃고 소리칠 수 있어서일지도 모른다고 추측해요.~Lautes Lachen und Schreien werden als mögliche Erklärung vermutet.~Laughing and screaming freely are proposed as a possible explanation.|큰 소리가 스트레스를 없앤다는 연구를 인용해요.~Eine Studie wird als Nachweis für die Wirkung lauter Geräusche zitiert.~A study is cited as proof that loud sounds remove stress.|모든 방문객에게 같은 효과가 있다고 단정해요.~Die Wirkung wird für alle Besucher als gleich dargestellt.~The speaker asserts the same effect for every visitor.|‘-는지도 모르겠어’는 이유에 대한 추측이에요. 연구 근거나 모든 사람에 대한 보장은 말하지 않아요.~Die Wendung -는지도 모르겠어 markiert eine Vermutung über den Grund, keinen Forschungsbeleg und keine Garantie für alle.~-는지도 모르겠어 makes the causal explanation tentative; it does not cite research or guarantee the effect for everyone.
smalltalk_c1_0087|나이 탓을 하는 자신을 어떻게 해석하나요?~Wie deutet die Person ihre eigene Erklärung mit dem Alter?~How does the speaker interpret their own tendency to blame age?|놀랐다는 사실을 인정하기 싫어서일 수 있다고 봐요.~Vielleicht möchte sie nicht zugeben, wie erschrocken sie war.~They think they may be reluctant to admit being scared.|나이 때문에 어지럽다는 의학적 진단을 확인해요.~Sie bestätigt eine medizinische Diagnose für altersbedingten Schwindel.~They confirm a medical diagnosis of age-related dizziness.|상대가 나이를 비난해서 화났다고 말해요.~Sie sagt, sie sei wegen einer Altersbemerkung der anderen Person wütend.~They say they are angry because the other person criticized their age.|‘인정하기 싫은가 봐’는 자기 태도에 대한 추측이에요. 어지럼증의 원인을 의학적으로 확정하지 않아요.~인정하기 싫은가 봐 deutet die eigene Haltung vorsichtig; eine medizinische Ursache wird nicht festgestellt.~인정하기 싫은가 봐 is a tentative interpretation of the speaker's attitude, not a medical explanation of dizziness.
smalltalk_c2_0078|놀이공원에 오는 이유를 어떻게 제시하나요?~Wie wird der mögliche Grund für einen Parkbesuch formuliert?~How is the possible reason for visiting the park presented?|놀이기구 외에 일상과 다른 모습을 경험하려는 이유도 있을 수 있다고 봐요.~Neben den Fahrgeschäften könnte auch das Erleben einer anderen Seite des eigenen Ichs eine Rolle spielen.~Besides rides, experiencing a different side of oneself might also be a reason.|모든 사람이 자기 삶을 싫어해서 온다고 단정해요.~Alle kämen eindeutig deshalb, weil sie ihr Leben ablehnten.~Everyone is said to come because they dislike their life.|놀이기구는 방문 이유가 전혀 아니라고 확정해요.~Fahrgeschäfte werden als Besuchsgrund vollständig ausgeschlossen.~Rides are completely ruled out as a reason to visit.|‘만’과 ‘아닐까’가 중요해요. 기존 이유에 다른 가능성을 더하며, 모든 사람의 동기를 단정하지 않아요.~만 und 아닐까 erweitern eine Erklärung um eine Möglichkeit. Sie legen nicht die Motive aller Besucher fest.~만 and 아닐까 add a possible explanation without claiming to know every visitor's motives.
smalltalk_c2_0080|다시 타고 싶은 이유에 대한 해석은 무엇인가요?~Wie wird der Wunsch nach einer weiteren Fahrt gedeutet?~How is the desire for another ride interpreted?|공포 자체보다 공포 뒤의 해방감을 즐기는 것일 수 있어요.~Vielleicht reizt eher die Erleichterung danach als die Angst selbst.~Perhaps the release afterward is enjoyed more than the fear itself.|다시 타고 싶다는 것은 처음부터 무섭지 않았다는 증거예요.~Der Wunsch beweist, dass von Anfang an keine Angst bestand.~Wanting another ride proves there was no fear in the first place.|공포 자체를 더 좋아한다는 결론이 확정됐어요.~Es steht fest, dass die Angst selbst stärker geschätzt wird.~It is certain that fear itself is what is enjoyed more.|‘-지도 모르겠어’는 가설을 남겨요. 무서웠다는 전제를 지우지 않고, 즐거움의 시점을 다시 해석해요.~Die Aussage bleibt eine Vermutung. Sie bestreitet die Angst nicht, sondern verortet den Genuss möglicherweise in der Zeit danach.~The statement remains tentative. It does not deny the fear; it suggests that enjoyment may lie in what follows it.
smalltalk_c2_0082|일상의 불확실성에 관한 마지막 말은 무엇을 나타내나요?~Was drückt der letzte Gedanke über Unsicherheit im Alltag aus?~What does the final thought about uncertainty in everyday life express?|일상에서도 그렇게 받아들일 수 있으면 좋겠다는 바람이에요.~Es ist der Wunsch, Unsicherheit auch im Alltag so annehmen zu können.~It expresses a wish to welcome uncertainty that way in everyday life too.|모든 불확실성을 이미 즐겁게 받아들인다는 보고예요.~Es ist ein Bericht darüber, dass jede Unsicherheit bereits Freude macht.~It reports that every uncertainty is already welcomed happily.|상대에게 불안을 느끼지 말라는 명령이에요.~Es ist eine Aufforderung, keine Unsicherheit mehr zu empfinden.~It orders the other person not to feel anxious.|‘-수 있다면 좋을 텐데’는 조건을 둔 바람이에요. 일상에서 이미 실현됐다는 주장이나 상대를 향한 명령이 아니에요.~Die Bedingung mit dem Wunsch sagt weder, dass es im Alltag schon gelingt, noch fordert sie es von der anderen Person.~The conditional wish neither claims this already happens in daily life nor demands it of the listener.
smalltalk_c2_0083|화자는 아쉬움과 상대의 취향을 어떻게 함께 다루나요?~Wie verbindet die Person Enttäuschung mit den Vorlieben des Gegenübers?~How does the speaker balance disappointment and the other person's preferences?|아쉬움은 인정하면서 함께 즐길 선택을 더 중요하게 봐요.~Sie erkennt ihre Enttäuschung an, gewichtet gemeinsames Vergnügen aber höher.~They acknowledge disappointment while valuing a choice both can enjoy more highly.|아쉬움이 없었으므로 포기한 선택에는 의미가 없다고 봐요.~Ohne Enttäuschung habe der Verzicht keine Bedeutung.~They say there was no disappointment, so giving it up had no significance.|상대가 싫어해도 함께 해야 좋은 데이트라고 봐요.~Ein gutes Date verlange gemeinsames Mitmachen trotz Abneigung.~They say a good date requires doing it together despite the other's dislike.|‘아쉽기는 하지만’은 감정을 없애지 않아요. 뒤에서 강요보다 함께 즐기는 것을 우선하는 판단이 이어져요.~아쉽기는 하지만 lässt die Enttäuschung bestehen. Danach wird gemeinsames Vergnügen gegenüber Druck bevorzugt.~아쉽기는 하지만 preserves the disappointment, then prioritizes shared enjoyment over pressure.
smalltalk_c2_0084|운행 중단을 바라보는 관점은 어떻게 바뀌나요?~Wie verändert sich der Blick auf die geschlossene Attraktion?~How does the view of the closed ride change?|처음의 큰 아쉬움을 나중에는 다음 만남의 이유로 다시 봐요.~Die anfängliche Enttäuschung wird später als Anlass für ein Wiedersehen gedeutet.~Initial disappointment is later reframed as a reason for another meeting.|처음부터 다음 약속을 만들려고 운행 중단을 계획했어요.~Die Schließung wurde von Anfang an geplant, um ein Wiedersehen zu erreichen.~The closure was planned from the start to create another date.|하루를 망쳤다는 판단을 끝까지 그대로 유지해요.~Die Bewertung als verdorbener Tag bleibt unverändert.~The judgment that the day was ruined remains unchanged.|‘보는 순간’과 ‘지금 생각하면’이 관점의 시간을 나눠요. 나중에 의미를 다시 붙인 것이지 처음부터 세운 계획은 아니에요.~Der erste Moment und der jetzige Rückblick werden getrennt. Die neue Bedeutung entsteht nachträglich, nicht durch einen ursprünglichen Plan.~The initial moment and the later reflection are distinct. The new meaning is retrospective, not evidence of an original plan.
smalltalk_c2_0085|사진에 대한 평가에서 무엇이 바뀌나요?~Was verändert sich in der Bewertung des Fotos?~What changes in the evaluation of the photo?|잘 나온 모습만 남기려던 생각에서 솔직한 감정의 기록도 가치 있을 수 있다고 봐요.~Neben schmeichelhaften Bildern könnte auch ein ehrlicher Gefühlsausdruck wertvoll sein.~Beyond flattering images, an honest record of emotion might also be valuable.|잘못 나온 사진은 모두 좋은 사진보다 낫다고 단정해요.~Jedes misslungene Foto sei grundsätzlich besser als ein gelungenes.~Every bad photo is declared better than every good one.|예쁘게 나온 사진을 원했던 마음은 처음부터 없었다고 해요.~Der Wunsch nach schmeichelhaften Fotos habe nie bestanden.~The speaker says they never wanted flattering photos in the first place.|‘싶어 했는데’는 이전 선호를 인정하고 ‘-일 수도’는 새로운 가능성을 열어요. 모든 사진에 대한 법칙을 만들지 않아요.~Die frühere Vorliebe bleibt erhalten; -일 수도 öffnet eine neue Möglichkeit, keine allgemeine Fotoregel.~The earlier preference is acknowledged, while -일 수도 opens a new possibility rather than a universal rule about photos.
smalltalk_c2_0086|즐거웠던 하루의 이유를 어떻게 정리하나요?~Wie wird erklärt, warum der Tag schön war?~How does the speaker explain why the day was enjoyable?|불편한 일도 있었지만 함께 겪은 점이 좋았던 이유인 듯해요.~Trotz Unannehmlichkeiten scheint das gemeinsame Erleben den Tag schön gemacht zu haben.~Despite inconveniences, sharing the experience seems to have made the day good.|불편한 일이 하나도 없었기 때문에 완벽한 하루였어요.~Der Tag war perfekt, weil es keinerlei Unannehmlichkeiten gab.~The day was perfect because there were no inconveniences.|기다리고 젖은 일이 모든 사람에게 언제나 즐겁다는 뜻이에요.~Warten und Nasswerden seien für alle immer angenehm.~Waiting and getting wet are said to be enjoyable for everyone at all times.|‘-는데도’가 불편함과 즐거움의 공존을 남기고 ‘-였나 봐’는 함께한 경험에 대한 해석을 제시해요.~Trotz -는데도 bleiben Mühen und Freude nebeneinander bestehen. -였나 봐 deutet das gemeinsame Erlebnis als Grund.~-는데도 preserves both inconvenience and enjoyment; -였나 봐 offers shared experience as the inferred reason.
smalltalk_c1_0017|높은 찬성 비율만으로 결론을 내리기 어려운 이유는 무엇인가요?~Warum reicht die hohe Zustimmungsquote hier nicht für eine Schlussfolgerung?~Why is the high approval rate not sufficient for a conclusion here?|표본이 치우쳤다면 결과를 일반화할 범위가 제한될 수 있어요.~Eine verzerrte Stichprobe kann die Verallgemeinerbarkeit begrenzen.~A biased sample may limit how broadly the result can be generalized.|찬성한 사람들은 실제 의견이 없다는 뜻이에요.~Die Zustimmenden hätten keine wirkliche Meinung.~It means those who agreed have no real opinion.|찬성 비율이 높을수록 조사 결과가 반드시 틀려요.~Je höher die Zustimmung, desto sicherer ist das Ergebnis falsch.~The higher the approval, the more certain the result is false.|문장은 표본의 치우침을 조건으로 결론의 범위를 묻고 있어요. 찬성 의견 자체를 거짓이라고 말하지 않아요.~Die Frage betrifft die Reichweite einer Schlussfolgerung bei verzerrter Auswahl, nicht die Echtheit einzelner Meinungen.~The question concerns the scope of inference under sampling bias, not whether individual opinions are genuine.
smalltalk_c1_0018|상관관계가 보인 뒤 제안하는 다음 단계는 무엇인가요?~Welcher Schritt wird nach dem Erkennen einer Korrelation vorgeschlagen?~What next step is proposed after observing a correlation?|다른 설명이 가능한지 먼저 살펴봐요.~Zunächst werden alternative Erklärungen geprüft.~First examine whether other explanations are possible.|상관관계를 확인했으니 인과관계도 확정해요.~Mit der Korrelation wird auch die Ursache als erwiesen angesehen.~Treat causation as confirmed because correlation has been observed.|다른 설명이 있을 수 있으니 모든 자료를 버려요.~Wegen möglicher Alternativen werden sämtliche Daten verworfen.~Discard all the data because alternatives may exist.|‘-아도’는 상관관계를 인정하면서도 추가 검토가 필요하다는 뜻이에요. 자료를 버리거나 인과를 확정하라는 말이 아니에요.~Die Korrelation wird anerkannt, reicht aber nicht ohne Prüfung weiterer Erklärungen. Weder Datenverwerfung noch ein Kausalbeweis wird verlangt.~The correlation is acknowledged, but further explanations must be considered; neither discarding the data nor declaring causation follows.
smalltalk_c2_0018|이 문장에서 처리 속도는 어떤 근거로 취급되나요?~Wie wird Verarbeitungsgeschwindigkeit als Begründung eingeordnet?~How is processing speed treated as a justification?|인간의 재검토를 생략하기에는 충분하지 않은 근거예요.~Sie reicht allein nicht aus, um auf menschliche Nachprüfung zu verzichten.~It is insufficient on its own to justify omitting human review.|빠르면 어떤 인간의 검토도 필요 없다는 충분한 근거예요.~Hohe Geschwindigkeit macht jede menschliche Prüfung überflüssig.~Speed is sufficient to make all human review unnecessary.|빠른 처리 자체를 금지해야 한다는 근거예요.~Sie ist ein Grund, schnelle Verarbeitung an sich zu verbieten.~It is a reason to prohibit fast processing itself.|‘이유만으로’는 속도의 충분성을 제한해요. 자동 처리나 빠른 속도 자체를 금지하는 문장은 아니에요.~이유만으로 begrenzt die Begründungskraft der Geschwindigkeit. Schnelle oder automatische Bearbeitung wird nicht grundsätzlich verboten.~이유만으로 limits the sufficiency of speed as a reason; it does not prohibit fast or automated processing itself.
smalltalk_c2_0076|동의와 관련해 어떤 문제를 살피고 있나요?~Welches Problem wird trotz Einwilligung untersucht?~What concern is examined even where consent exists?|권력 차이 때문에 거절이 실질적으로 어려울 수 있어요.~Ein Machtgefälle kann eine tatsächliche Ablehnung erschweren.~A power imbalance can make refusal difficult in practice.|동의 표시가 있으면 거절의 자유도 언제나 보장돼요.~Eine Zustimmung garantiert stets die Freiheit zur Ablehnung.~An indication of consent always guarantees freedom to refuse.|권력 차이가 있으면 모든 동의는 법적으로 무효라고 확정해요.~Jede Zustimmung bei Machtgefälle wird rechtlich für unwirksam erklärt.~All consent under unequal power is declared legally invalid.|‘동의가 있어도’는 형식적 동의와 실제 거절 가능성을 구별해요. 특정한 법적 무효 판단을 내리지는 않아요.~Die Frage trennt formale Zustimmung von praktisch möglicher Ablehnung, ohne ein konkretes Rechtsurteil zu fällen.~The question distinguishes formal consent from practical freedom to refuse without making a specific legal ruling.
smalltalk_b2_0125|소지품 보관 지시의 근거는 어디에 있나요?~Worauf stützt sich die Aufforderung zum Verstauen der Gegenstände?~What is the source of the instruction to store belongings?|안내문에 쓰인 내용을 근거로 확인해요.~Die Person bezieht sich auf einen schriftlichen Hinweis.~The speaker refers to a written notice.|화자가 직접 새 규칙을 만들어요.~Die Person erlässt selbst eine neue Regel.~The speaker creates a new rule themselves.|앞서 물건을 잃어버렸다고 고백해요.~Die Person berichtet vom eigenen Verlust eines Gegenstands.~The speaker admits having lost an item earlier.|‘안내문에 … 쓰여 있어’가 출처예요. 주머니 확인 질문이 상대의 과거 분실을 증명하지는 않아요.~Die Quelle ist der schriftliche Hinweis. Die Taschenkontrolle beweist keinen früheren Verlust.~The source is the written notice. Asking about pockets does not establish that the other person lost anything earlier.
smalltalk_b2_0128|사진에 대한 태도는 무엇인가요?~Welche Haltung zeigt die Person zum Foto?~What is the speaker's attitude toward the photo?|웃긴 사진임은 인정하지만 자신의 모습 때문에 인화는 원하지 않아요.~Sie findet das Foto lustig, möchte es wegen des eigenen Aussehens aber nicht ausdrucken lassen.~They acknowledge it is funny but do not want a print because of how they look.|사진이 웃겨서 꼭 인화하고 싶어 해요.~Weil das Foto lustig ist, will sie es unbedingt ausdrucken lassen.~They definitely want a print because it is funny.|다른 사람이 못생기게 나와서 사진을 삭제하라고 명령해요.~Sie verlangt die Löschung, weil die andere Person unvorteilhaft aussieht.~They order it deleted because the other person looks bad.|‘사진은 … 웃기지만’과 ‘나는 … 뽑고 싶지는 않아’를 함께 읽어요. 내 모습에 대한 평가와 인화 거절이지 상대 외모의 평가가 아니에요.~Der Kontrast betrifft das eigene Bild und den Wunsch nach einem Ausdruck, nicht das Aussehen des Gegenübers.~The contrast concerns the speaker's own appearance and choice about printing, not a judgment of the other person's appearance.
'''

def nuance_rows():
    result = {}
    for line in NUANCE.strip().splitlines():
        sid, prompt, answer, wrong1, wrong2, explanation = line.split('|')
        assert sid not in result, sid
        result[sid] = dict(prompt=tri(prompt), options=[tri(answer), tri(wrong1), tri(wrong2)], explanation=tri(explanation))
    return result

def scene_options():
    result = {}
    for line in SCENE_OPTIONS.strip().splitlines():
        if line.strip():
            key, a, b = line.split('|')
            assert key not in result, key
            result[key] = [a, b]
    assert len(result) == 209
    return result

def build():
    data = json.loads(SOURCE.read_text(encoding='utf-8'))
    phrases = data['phrases']
    by_id = {p['id']: p for p in phrases}
    nuance = nuance_rows()
    lessons = []
    for row in ROWS.strip().splitlines():
        if not row.strip():
            continue
        level, topic, slug, nums, title, scene = row.split('|')
        ids = [f'smalltalk_{level}_{int(num):04d}' for num in nums.split(',')]
        ps = [by_id[i] for i in ids]
        lesson_id = f'smalltalk.{level}.{topic}.{slug}'
        scene_tri = tri(scene)
        questions = []
        for p in ps:
            options = [p, *alternatives(p, phrases)]
            # Stable rotation avoids an answer-position cue in static exports.
            offset = int(p['id'].split('_')[-1]) % 3
            options = options[offset:] + options[:offset]
            pm = meaning(p)
            questions.append({
                'id': f'{lesson_id}.{p["id"]}.meaning',
                'type': 'choice', 'skill': 'meaning',
                'prompt': {
                    'ko': f'“{p["ko"]}”\n이 말의 전체 뜻과 맞는 것을 고르세요.',
                    'de': f'„{p["ko"]}“\nWelche Bedeutung gibt die ganze Äußerung wieder?',
                    'en': f'“{p["ko"]}”\nWhich meaning matches the whole utterance?',
                },
                'options': [meaning(o) for o in options],
                'correctIndex': options.index(p),
                'explanation': {
                    'ko': f'“{p["ko"]}”의 뜻을 그대로 옮긴 선택지가 정답이에요. 언제 일인지, 누구 이야기인지, 묻는 말인지 말하는 말인지도 함께 확인하세요.',
                    'de': f'Gemeint ist: {pm["de"]} Achte auch darauf, wann etwas passiert, wer oder was gemeint ist und ob es eine Frage oder eine Aussage ist.',
                    'en': f'The meaning is: {pm["en"]} Pay attention to the time reference, who or what is being referred to, and whether it is a question or a statement.',
                },
                'sourceIds': [p['id']], 'audioKo': p['ko'], 'evidenceKo': p['ko'],
            })
            if p['id'] in nuance:
                authored = nuance[p['id']]
                q = questions[-1]
                q['prompt'] = {lang: (f'„{p["ko"]}“' if lang == 'de' else f'“{p["ko"]}”') + f'\n{authored["prompt"][lang]}' for lang in ('ko','de','en')}
                opts = authored['options']
                q['options'] = opts[offset:] + opts[:offset]
                q['correctIndex'] = q['options'].index(opts[0])
                q['explanation'] = authored['explanation']
        anchor = ps[0]
        # Contrast the same scene's intention, time, referent or strength; do not
        # ask learners to eliminate unrelated categories or infer an audience.
        scene_key = f'{level}.{topic}.{slug}'
        scene_distractors = scene_options()[scene_key]
        options = [anchor['ko'], *scene_distractors]
        offset = len(ids) % 3
        options = options[offset:] + options[:offset]
        questions.append({
            'id': f'{lesson_id}.situation', 'type': 'choice', 'skill': 'situation',
            'prompt': {
                'ko': scene_tri['ko'] + '\n이 뜻을 가장 정확히 전하는 표현은 무엇인가요?',
                'de': scene_tri['de'] + '\nWelche Äußerung drückt genau diese Absicht aus?',
                'en': scene_tri['en'] + '\nWhich expression says exactly this?',
            },
            'options': [{lang: o for lang in ('ko', 'de', 'en')} for o in options],
            'correctIndex': options.index(anchor['ko']),
            'explanation': {
                'ko': f'“{anchor["ko"]}” — {scene_tri["ko"]}',
                'de': f'„{anchor["ko"]}“ bedeutet: {meaning(anchor)["de"]}',
                'en': f'“{anchor["ko"]}” means: {meaning(anchor)["en"]}',
            },
            'sourceIds': ids, 'audioKo': anchor['ko'], 'evidenceKo': anchor['ko'],
        })
        lessons.append({
            'id': lesson_id, 'kind': 'smalltalk', 'level': level, 'topicId': topic,
            'title': tri(title),
            'intro': {
                'ko': scene_tri['ko'] + ' 이어지는 표현도 함께 익혀 보세요.',
                'de': scene_tri['de'] + ' Lerne auch die weiteren Ausdrücke dieser Lektion kennen.',
                'en': scene_tri['en'] + ' Explore the other expressions in this lesson too.',
            },
            'contentIds': ids, 'questions': questions,
        })
    return {'version': 1, 'lessons': lessons}

def validate(catalog):
    source = json.loads(SOURCE.read_text(encoding='utf-8'))
    phrases = {p['id']: p for p in source['phrases']}
    counts = collections.Counter()
    lessons = set()
    questions = set()
    topic_levels = set()
    for lesson in catalog['lessons']:
        assert set(lesson) == {'id','kind','level','topicId','title','intro','contentIds','questions'}
        lid = lesson['id']
        assert lid not in lessons, lid
        lessons.add(lid)
        assert lesson['kind'] == 'smalltalk'
        topic_levels.add((lesson['level'], lesson['topicId']))
        ids = lesson['contentIds']
        assert 0 < len(ids) <= CAP[lesson['level']], lid
        for sid in ids:
            assert sid in phrases, sid
            assert phrases[sid]['category'] == lesson['topicId'], sid
            assert phrases[sid]['level'] == lesson['level'], sid
            counts[sid] += 1
        covered = set()
        for item in (lesson['title'], lesson['intro']):
            validate_tri(item)
        for q in lesson['questions']:
            assert set(q) == {'id','type','skill','prompt','options','correctIndex','explanation','sourceIds','audioKo','evidenceKo'}, q['id']
            assert q['id'] not in questions, q['id']
            questions.add(q['id'])
            assert q['type'] == 'choice'
            assert q['skill'] in {'meaning','situation'}
            assert q['sourceIds'] and set(q['sourceIds']) <= set(ids)
            if q['skill'] != 'situation':
                covered.update(q['sourceIds'])
            validate_tri(q['prompt'])
            validate_tri(q['explanation'])
            assert len(q['options']) == 3
            assert 0 <= q['correctIndex'] < len(q['options'])
            for option in q['options']:
                validate_tri(option)
            for lang in ('ko','de','en'):
                assert len({o[lang] for o in q['options']}) == len(q['options']), q['id']
            assert q['audioKo'] == q['evidenceKo']
            assert q['evidenceKo'] in [phrases[s]['ko'] for s in q['sourceIds']]
            correct = q['options'][q['correctIndex']]
            if q['skill'] == 'meaning':
                sid = q['sourceIds'][0]
                expected = nuance_rows().get(sid, {}).get('options', [meaning(phrases[sid])])[0]
                assert correct == expected
            else:
                assert all(value == q['evidenceKo'] for value in correct.values())
        assert covered == set(ids), lid
        assert sum(q['skill'] == 'situation' for q in lesson['questions']) == 1
        assert len(lesson['questions']) == len(ids) + 1
    assert counts == collections.Counter({sid: 1 for sid in phrases}), counts - collections.Counter(phrases)
    expected = {(level, c['id']) for level in CAP for c in source['categories']}
    assert topic_levels == expected, expected - topic_levels
    park = [l['contentIds'] for l in catalog['lessons'] if l['level'] == 'a1' and l['topicId'] == 'theme_park_date']
    assert park == [[f'smalltalk_a1_{i:04d}' for i in group] for group in (range(91,95),range(95,99),range(99,101))]
    return {'expressions': len(counts), 'lessons': len(lessons), 'questions': len(questions),
            'authoredSituationContrasts': len(scene_options()) * 2, 'authoredNuanceQuestions': len(nuance_rows()),
            'topicLevelPairs': len(topic_levels), 'sourceSha256': hashlib.sha256(SOURCE.read_bytes()).hexdigest(),
            'lessonsByLevel': dict(collections.Counter(l['level'] for l in catalog['lessons']))}

def validate_tri(value):
    assert set(value) == {'ko','de','en'}, value
    for s in value.values():
        assert isinstance(s, str) and s.strip() == s and s and '\ufffd' not in s, value
        assert not any(x in s.lower() for x in ('todo', 'placeholder', 'lorem ipsum')), value

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--check', action='store_true')
    parser.add_argument('--review', type=Path, help='Write TSV with every option for semantic audit')
    args = parser.parse_args()
    catalog = build()
    receipt = validate(catalog)
    rendered = json.dumps(catalog, ensure_ascii=False, indent=2) + '\n'
    if args.check:
        assert DEST.read_text(encoding='utf-8') == rendered, 'Catalog differs from authored source'
    else:
        DEST.write_text(rendered, encoding='utf-8')
    if args.review:
        lines = ['question_id\tskill\tcorrect\twrong_1\twrong_2']
        for lesson in catalog['lessons']:
            for q in lesson['questions']:
                correct = q['options'][q['correctIndex']]['ko']
                wrong = [o['ko'] for i,o in enumerate(q['options']) if i != q['correctIndex']]
                lines.append('\t'.join([q['id'],q['skill'],correct,*wrong]))
        args.review.write_text('\n'.join(lines)+'\n', encoding='utf-8')
    print(json.dumps(receipt, ensure_ascii=False, indent=2))

if __name__ == '__main__':
    main()
