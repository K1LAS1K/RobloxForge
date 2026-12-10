--!strict
-- Original, server-owned, session-local arithmetic game. No Roblox service dependencies.
local Quiz={}
export type Question={id:number,a:number,b:number,choices:{number},answerIndex:number,started:number,deadline:number}
export type State={serial:number,score:number,correct:number,attempted:number,streak:number,nextIssue:number,question:Question?}
local function finite(v:any):boolean return type(v)=="number" and v==v and math.abs(v)<math.huge end
local function integer(v:any,lo:number,hi:number):boolean return finite(v) and v%1==0 and v>=lo and v<=hi end
function Quiz.new():State
	return {serial=0,score=0,correct=0,attempted=0,streak=0,nextIssue=0,question=nil}
end
function Quiz.issue(s:State,now:number,draw:(number,number)->number):Question?
	if not finite(now) or now<s.nextIssue or s.question or s.serial>=1000000 then return nil end
	local max=math.min(40,6+math.floor(s.correct/5)*4)
	local a,b=draw(1,max),draw(1,max)
	assert(integer(a,1,max) and integer(b,1,max),"random contract")
	local result=a+b
	local answers={result,result+1,result+3,math.max(0,result-1)}
	for i=4,2,-1 do
		local j=draw(1,i);assert(integer(j,1,i),"random contract")
		answers[i],answers[j]=answers[j],answers[i]
	end
	local index=assert(table.find(answers,result))
	s.serial+=1
	local q:Question={id=s.serial,a=a,b=b,choices=answers,answerIndex=index,started=now,deadline=now+20}
	s.question=q
	return q
end
function Quiz.submit(s:State,id:number,index:number,now:number):(boolean,string,number)
	local q=s.question
	if not q or id~=q.id or not integer(index,1,4) or not finite(now) or now<q.started then return false,"invalid",0 end
	-- Consume exactly once, including a late answer; no yielding between writes.
	s.question=nil;s.nextIssue=now+1;s.attempted+=1
	if now>q.deadline then s.streak=0;return true,"timeout",0 end
	if index~=q.answerIndex then s.streak=0;return true,"wrong",0 end
	s.correct+=1;s.streak+=1
	local points=10+math.floor(math.clamp((q.deadline-now)/20,0,1)*5)+math.min(10,s.streak-1)
	s.score=math.min(100000000,s.score+points)
	return true,"correct",points
end
function Quiz.expire(s:State,now:number):boolean
	local q=s.question
	if not q or not finite(now) or now<=q.deadline then return false end
	s.question=nil;s.streak=0;s.attempted+=1;s.nextIssue=now+1
	return true
end
return Quiz
