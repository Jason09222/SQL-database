-- comp3311 22T1 Assignment 1

-- View for Q1 represent all the distinct pair of student and program 
Create or replace view distinctid(student, program)
as
select distinct student, program
from program_enrolments;

-- View for Q1 represent student who has enrolled in more than 4 distinct programs at UNSW
Create or replace view Student_enrol(student, coursenum)
as
select d.student, count(*)
from distinctid d
group by d.student
having count(*) > 4;

-- Q1
create or replace view Q1(unswid, name)
as
--... SQL statements, possibly using other views/functions defined by you ...
select p.unswid, p.name
from People p
join Student_enrol s on (p.id = s.student)
;



-- View for Q2
create or replace view tutteachnum(staff, tutnum)
as
select c.staff, count(*)
from course_staff c
where c.role = 3004
group by c.staff;


-- Q2
create or replace view Q2(unswid, name, course_cnt)
as
--... SQL statements, possibly using other views/functions defined by you ...
select unswid, name, tutnum
from People p
join tutteachnum t on (p.id = t.staff)
where t.tutnum = (select max(tutnum) from tutteachnum)
;



-- View for filtrate the students who is an international student, id from student is the same from people.id
create or replace view international(id)
as 
select id
from students
where stype = 'intl';
--

-- View for filtrate the course which comes from School of Law
create or replace view Law(courseid)
as 
select c.id
from subjects s
join courses c on (s.id = c.subject)
join orgunits o on (s.offeredby = o.id)
where o.name = 'School of Law';
--

-- View for filtrate the student who studies the course of Law and gets HD for the course
create or replace view corres(student)
as
select c.student 
from course_enrolments c
join Law l on (c.course = l.courseid)
where c.mark > 85;

-- Q3
create or replace view Q3(unswid, name)
as
--... SQL statements, possibly using other views/functions defined by you ...
select p.unswid, p.name
from people p
join international i on (p.id = i.id)
join corres c on (p.id = c.student)
;




-- View for filtrate the student who is local 
create or replace view locals(id, unswid, name)
as 
select p.id, p.unswid, p.name
from People p
join students s on (s.id = p.id)
where s.stype = 'local';
--

-- View for filtrate the student who studies COMP9020 oe COMP9331
create or replace view corrs4(id, sub, term, unswid, name, student, code)
as 
select c.id, c.subject, c.term, l.unswid, l.name, o.student, s.code
from locals l 
join course_enrolments o on (o.student = l.id)
join courses c on (c.id = o.course)
join subjects s on (s.id = c.subject)
where s.code = 'COMP9020' or s.code = 'COMP9331'
order by l.name;
--

-- Q4
create or replace view Q4(unswid, name)
as
--... SQL statements, possibly using other views/functions defined by you ...
select distinct p.unswid, p.name
from People p 
join corrs4 c0 on (c0.unswid = p.unswid)
join corrs4 c1 on (c0.student = c1.student)
where c0.code <> c1.code and c0.term = c1.term
;



--
create or replace view my1
as
select c.term, t.year, o.mark, o.student, s.code
from courses c
join terms t on (c.term = t.id)
join course_enrolments o on (c.id = o.course)
join subjects s on (c.subject = s.id)
where t.year between 2009 and 2012 and s.code = 'COMP3311' and o.mark is not null
order by t.year
;
--
create or replace view calterm
as 
select m.term, count(*)
from my1 m
group by m.term
;
--

create or replace view failure
as
select m.term, count(m.term) 
from my1 m
--join calterm c on (m.term = c.term)
where m.mark < 50
group by m.term
;
--
create or replace view div
as
select c.term, CAST((f.count / CAST(c.count as decimal (7,4))) as decimal (7,4)) as failrate
from calterm c 
join failure f on (c.term = f.term)
;
--

-- Q5a
create or replace view Q5a(term, min_fail_rate)
as
--... SQL statements, possibly using other views/functions defined by you ...
select t.name, d.failrate
from terms t
join div d on (t.id = d.term)
where d.failrate = (select min(failrate) from div)
;

--Q5b
create or replace view my2
as
select c.term, t.year, o.mark, o.student, s.code
from courses c
join terms t on (c.term = t.id)
join course_enrolments o on (c.id = o.course)
join subjects s on (c.subject = s.id)
where t.year between 2016 and 2019 and s.code = 'COMP3311' and o.mark is not null
order by t.year
;
--
create or replace view calterm2
as 
select m.term, count(*)
from my2 m
group by m.term
;
--
create or replace view failure2
as
select m.term, count(m.term) 
from my2 m
--join calterm c on (m.term = c.term)
where m.mark < 50
group by m.term
;
--
create or replace view div2
as
select c.term, CAST((f.count / CAST(c.count as decimal (7,4))) as decimal (7,4)) as failrate
from calterm2 c 
join failure2 f on (c.term = f.term)
;

-- Q5b
create or replace view Q5b(term, min_fail_rate)
as
--... SQL statements, possibly using other views/functions defined by you ...
select t.name, d.failrate
from terms t
join div2 d on (t.id = d.term)
where d.failrate = (select min(failrate) from div2)
;


-- Q6
create or replace function 
	Q6(id integer,code text) returns integer
as $$

select o.mark
from subjects s
join courses c on (s.id = c.subject)
join course_enrolments o on (o.course = c.id)
join people p on (p.id = o.student)
where p.id = $1 and s.code = $2;

--... SQL statements, possibly using other views/functions defined by you ...
$$ language sql;


-- Q7
create or replace function 
	Q7(year integer, session text) returns table (code text)
as $$
--... SQL statements, possibly using other views/functions defined by you ...
select s.code 
from subjects s 
join courses c on (s.id = c.subject)
join terms t on (c.term = t.id)
where t.year = $1 and t.session = $2 and s.career = 'PG' and substring(s.code, 1, 4) = 'COMP';
$$ language sql;

--




-- Q8
create or replace function
	Q8(zid integer) returns setof TermTranscriptRecord
as $$
--... SQL statements, possibly using other views/functions defined by you ...
declare 
TTR TermTranscriptRecord;
r record;
p text := ''; 
n integer := 0;
M integer := 0;  -- mark received in a course
U integer := 0;  -- units of credit for a course
MU integer := 0;
sumUOC integer := 0;
sumMU integer := 0;
sumU integer := 0; 
overall text := 'OVAL';
overallPASSED integer := 0;
overallWAM integer := 0;
overallsumU integer := 0;
overallsumMU integer := 0;

begin
	for r in 
		select p.unswid, s.uoc, o.mark, o.grade, CAST (termName(t.id) AS char(4)) as named
		from terms t
		join courses c on (t.id = c.term)
		join subjects s on (c.subject = s.id)
		join course_enrolments o on (c.id =  o.course)
		join People p on (p.id = o.student)
		where p.unswid = zid
		order by t.id

	loop
		if (p <> r.named and n > 0) then
			TTR.term := p;

			if (sumU = 0) then
				TTR.termwam := null;
			else
				TTR.termwam := CAST((sumMU / CAST(sumU as decimal (7,0))) as decimal (7,0));
			end if;

			if (TTR.termwam = 0) then
				TTR.termwam := null;
			end if;

			if (sumUOC = 0) then
				TTR.termuocpassed := null;
			else 
        		TTR.termuocpassed := sumUOC;
			end if;
			overallPASSED := overallPASSED + sumUOC;
			overallsumMU := overallsumMU + sumMU;
			overallsumU := overallsumU + sumU;
			return next TTR;
			n := 0;
			M := 0; 
			U := 0;
			MU := 0;
			sumUOC := 0;
			sumMU := 0;
			sumU := 0; 	
		end if;
		--
		n := n + 1;
		p := r.named;
		M := r.mark;
		U := r.uoc;
		if (M is not null) then
			MU := M * U;
			sumMU := sumMU + MU;
			sumU := sumU + U;
		end if;
	
		--
		if (r.grade != 'GP') then 
			if (r.grade != 'EC') then
				if (r.grade != 'FL') then
					sumUOC := sumUOC + r.uoc;
				end if;
			end if;
		end if;
		--
	end loop;
	--
	if (n > 0) then
		TTR.term := p;
		if (sumU = 0) then
			TTR.termwam := null;
		else
			TTR.termwam := CAST((sumMU / CAST(sumU as decimal (7,0))) as decimal (7,0));
		end if;

		if (TTR.termwam = 0) then
			TTR.termwam := null;
		end if;

		if (sumUOC = 0) then
			TTR.termuocpassed := null;
		else 
        	TTR.termuocpassed := sumUOC;
		end if;
		overallPASSED := overallPASSED + sumUOC;
		overallsumMU := overallsumMU + sumMU;
		overallsumU := overallsumU + sumU;
		return next TTR;
	end if;
	--
	TTR.term := overall;
	TTR.termuocpassed := overallPASSED;
	if (overallPASSED = 0) then
		TTR.termuocpassed = null;
	end if;

	if (overallsumMU = 0 and overallsumU = 0 and TTR.termuocpassed is null) then
	else 
		if (overallsumU = 0) then
			TTR.termwam := null;
		else
			TTR.termwam := CAST(CAST(overallsumMU as decimal (7,0)) / CAST(overallsumU as decimal (7,0)) as decimal (7,0)); 
		end if;
		if (TTR.termwam = 0) then
			TTR.termwam := null;
		end if;
		return next TTR;
	end if;
	--
end;
$$ language plpgsql;


-- Q9
create or replace function 
	Q9(gid integer) returns setof AcObjRecord
as $$
--... SQL statements, possibly using other views/functions defined by you ...
declare
	AcObjRecords AcObjRecord;
	r record;
	y record;
	t acadobjectgrouptype;
	u textstring;
	--
begin
	-- 
	select ac.gtype into t
	from acad_object_groups ac
	where ac.id = gid;
	--
	select ac.definition into u
	from acad_object_groups ac
	where ac.id = gid;
	-- 
	if (u is not null) then 

	else -- enumerated
	
		if (t = 'subject') then
			for r in 
				select sub.code, a.id, a.glogic
				from acad_object_groups a 
				join subject_group_members sgm on (sgm.ao_group = a.id)
				join subjects sub on (sub.id = sgm.subject)
				where a.id = gid
				order by sub.code

			loop
				for y in 
					select sub.code
					from acad_object_groups a 
					join subject_group_members sgm on (sgm.ao_group = a.id)
					join subjects sub on (sub.id = sgm.subject)
					where r.id = a.parent
					order by sub.code

				loop
					AcObjRecords.objtype := 'subject';
					AcObjRecords.objcode := y.code;
					return next AcObjRecords;
				end loop;
				--
				AcObjRecords.objtype := 'subject';
				AcObjRecords.objcode := r.code;
				return next AcObjRecords;

			end loop;
		end if;

		if (t = 'stream') then
			for r in 
				select stm.code, a.id, a.glogic
				from acad_object_groups a 
				join stream_group_members sgm2 on (sgm2.ao_group = a.id)
				join streams stm on (stm.id = sgm2.stream)
				where a.id = gid
				order by stm.code

			loop
				for y in 
					select stm.code
					from acad_object_groups a 
					join stream_group_members sgm2 on (sgm2.ao_group = a.id)
					join streams stm on (stm.id = sgm2.stream)
					where r.id = a.parent
					order by stm.code

				loop
					AcObjRecords.objtype := 'stream';
					AcObjRecords.objcode := y.code;
					return next AcObjRecords;
				end loop;
				--
				AcObjRecords.objtype = 'stream';
				AcObjRecords.objcode = r.code;
				return next AcObjRecords;

			end loop;
		end if;

		if (t = 'program') then
			for r in 
				select pro.code, a.id, a.glogic
				from acad_object_groups a 
				join program_group_members pgm on (pgm.ao_group = a.id)
				join programs pro on (pro.id = pgm.program)
				where a.id = gid
				order by stm.code

			loop
				for y in 
					select pro.code
					from acad_object_groups a 
					join program_group_members pgm on (pgm.ao_group = a.id)
					join programs pro on (pro.id = pgm.program)
					where r.id = a.parent
					order by stm.code

				loop
					AcObjRecords.objtype := 'program';
					AcObjRecords.objcode := y.code;
					return next AcObjRecords;
				end loop;
				--
				AcObjRecords.objtype = 'program';
				AcObjRecords.objcode = r.code;
				return next AcObjRecords;

			end loop;
		end if;
	end if;
	--
end;
$$ language plpgsql;


-- Q10
create or replace function
	Q10(code text) returns setof text
as $$
--... SQL statements, possibly using other views/functions defined by you ...
declare
result text;
r record;
y record;
recid integer;
codecp text := code;

begin

	select a.id into recid
	from subjects sub1
	join subject_prereqs sp on (sub1.id = sp.subject)
	join rules ru on (sp.rule = ru.id)
	join acad_object_groups a on (a.id = ru.ao_group)
	where sub1.code = codecp;


	for r in 
		select sub.code, a0.id, a0.glogic
		from acad_object_groups a0
		join subject_group_members sgm on (sgm.ao_group = a0.id)
		join subjects sub on (sub.id = sgm.subject)
		where a0.id = recid
		order by sub.code

		loop
			for y in 
				select sub.code
				from acad_object_groups a1 
				join subject_group_members sgm on (sgm.ao_group = a1.id)
				join subjects sub on (sub.id = sgm.subject)
				where r.id = a1.parent
				order by sub.code

			loop
				result := y.code;
				return next result;
			end loop;
				--

		end loop;
end;
$$ language plpgsql;
------
