# Cohort Analysis and User Retention

 For this GoIT project, I compared users who signed up organically with those who signed up through a promotion. I wanted to see which channel brought in more users and whether those users kept coming back in the months after sign-up.

 The first thing I had to sort out was the dates. In the registration and activity tables, they were stored as text in different formats. I standardised them in PostgreSQL and joined the tables by user ID. Then I grouped users by sign-up month and used a filter in Google Sheets to compare how often each group came back at the same point after sign-up.

 Organic accounted for 358 sign-ups, compared with 242 from promo. Organic users also tended to return at higher rates in later months. The analysis doesn’t tell me why, but it gives me a next step: check when the retention gap was widest and whether it showed up across several sign-up months.

<img width="602" height="287" alt="image" src="https://github.com/user-attachments/assets/91b62705-87d1-42ed-b8e3-546c2eb9e9e8" />  <img width="621" height="287" alt="image" src="https://github.com/user-attachments/assets/99aecf34-1d2a-4489-887d-96ab4910cb8f" />




**Tools:** PostgreSQL, DBeaver and Google Sheets.
