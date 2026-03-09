const {Gomoku}=require('./index');
test('Winning condition',()=>{const g=new Gomoku();g.play(0,0,1);g.play(1,1,1);g.play(2,2,1);g.play(3,3,1);expect(g.play(4,4,1)).toBe(true);});
