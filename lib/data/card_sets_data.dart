import 'package:move_machine/models/card_set.dart';

class CardSetsData {
  static List<CardSet> getDefaultCardSets() {
    return [
      CardSet(
        id: 'dance_moves',
        name: 'Dance Moves',
        cards: [
          GameCard(
            id: 'disco_finger',
            name: 'Disco Finger',
            description:
                'Do the Disco-Move and touch the pointing finger of your partner',
          ),
          GameCard(
            id: 'body_wave',
            name: 'Body Wave',
            description:
                'Do the wave that lets you move all four arms up and down in sequence',
          ),
          GameCard(
            id: 'michael_jackson',
            name: 'Michael Jackson Jump',
            description:
                'Stand in front of each other and swing on your toes and scream HuuHuuuuu',
          ),
          GameCard(
            id: 'twerk',
            name: 'Twerk',
            description: 'Hook your partner and turn around one full swing',
          ),
        ],
      ),
      CardSet(
        id: 'adult',
        name: 'Adult',
        cards: [
          GameCard(
            id: 'tongue_peace',
            name: 'Tongue Peace',
            description:
                'Put your tongue through your fingers and make a licking motion to your partner',
          ),
          GameCard(
            id: 'booty_clap',
            name: 'Booty Clap',
            description: 'Clap your partner\'s butt',
          ),
          GameCard(id: 'moan', name: 'Moan', description: 'Do a sexy moan'),
          GameCard(
            id: 'fingering',
            name: 'Fingering',
            description:
                'Fold in your middle and ring fingers from an outstretched hand and clap those fingers with your partner',
          ),
        ],
      ),
      CardSet(
        id: 'handshake',
        name: 'Handshake',
        cards: [
          GameCard(
            id: 'thumb_fight',
            name: 'Thumb Fight',
            description:
                'Mimic a thumb fight with your partner. Both thumbs need to be in the winner pose once.',
            emoji: '👍',
          ),
          GameCard(
            id: 'rocket_high_five',
            name: 'Rocket High Five',
            description:
                'Touch both hands like a high five. Then launch them straight up into the air together — blast off with rocket sound!',
            emoji: '🚀',
          ),
          GameCard(
            id: 'hand_hug',
            name: 'Hand Hug',
            description:
                'Players press their palms together and wrap their thumbs around the back of each other\'s hand — a gentle hand hug.',
            emoji: '🤝',
          ),
          GameCard(
            id: 'awkward_handshake',
            name: 'Awkward Handshake',
            description:
                'Each player commits to a different handshake style — and both hands collide in a delightfully awkward mess of mixed signals.',
            emoji: '🤷',
          ),
        ],
      ),
      CardSet(
        id: 'crazy_animals',
        name: 'Crazy Animals',
        cards: [
          GameCard(
            id: 'snake_kiss',
            name: 'Snake Kiss',
            description:
                'Do the snake movement with your arm and "kiss" your partner\'s snake',
          ),
          GameCard(
            id: 'elephant_handshake',
            name: 'Elephant Handshake',
            description:
                'Make the elephant trunk with your arms and shake the hand of the other player',
          ),
          GameCard(
            id: 'kangaroo_swap',
            name: 'Kangaroo Swap',
            description:
                'Bounce like a Kangaroo to the position of the other player',
          ),
          GameCard(
            id: 'flamingo_stand',
            name: 'Flamingo Stand',
            description:
                'Stand with your partner like a Flamingo on one leg and move your arms like wings up and down',
          ),
        ],
      ),
    ];
  }
}
