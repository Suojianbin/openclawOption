const fs=require('fs');
// simple gomoku check to place a piece
class Gomoku {
  constructor(size=15){this.size=size;this.board=Array.from({length:size},()=>Array(size).fill(0));}
  play(x,y,player){if(this.board[y][x])throw new Error('cell occupied');this.board[y][x]=player;return this.checkWin(x,y,player);}
  checkWin(x,y,p){const dirs=[[1,0],[0,1],[1,1],[1,-1]];for(const [dx,dy] of dirs){let count=1;for(let k=1;k<5;k++){let nx=x+dx*k,ny=y+dy*k;if(nx<0||nx>=this.size||ny<0||ny>=this.size||this.board[ny][nx]!=p)break;count++;}
    for(let k=1;k<5;k++){let nx=x-dx*k,ny=y-dy*k;if(nx<0||nx>=this.size||ny<0||ny>=this.size||this.board[ny][nx]!=p)break;count++;}
    if(count>=5)return true;
  }return false;}
}
module.exports={Gomoku};
