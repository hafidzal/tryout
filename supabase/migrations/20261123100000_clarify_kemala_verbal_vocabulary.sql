  -- Clarify single-word vocabulary questions in Kemala NST 1 Latihan 1.
  begin;

  with corrections (
    word, prompt, answer, explanation, option_a, option_b, option_c, option_d, option_e
  ) as (
    values
      ('CEKAK', 'Pilih sinonim CEKAK dalam bahasa Jawa untuk menyatakan ukuran yang tidak panjang.', 'E', 'Dalam bahasa Jawa, cekak berarti pendek atau singkat. Pada konteks ukuran panjang, padanannya adalah pendek.', null, null, null, null, 'pendek'),
      ('SKEPTIS', 'Pilih sinonim kata SKEPTIS.', 'D', 'Sikap skeptis adalah sikap ragu terhadap sesuatu yang belum didukung bukti memadai.', null, null, null, 'ragu', null),
      ('NYENYAK', 'Pilih sinonim kata NYENYAK.', 'B', 'Tidur nyenyak berarti tidur lelap.', null, 'lelap', null, null, null),
      ('DEKADE', 'Pilih sinonim kata DEKADE.', 'D', 'Dekade dan dasawarsa sama-sama berarti kurun sepuluh tahun.', null, null, null, 'dasawarsa', null),
      ('KEDAP', 'Pilih kata yang paling dekat maknanya dengan KEDAP dalam frasa «kedap udara».', 'B', 'Dalam konteks kedap udara, rapat berarti tidak bisa dilalui udara.', 'buntu', 'rapat', null, null, null),
      ('AKTUAL', 'Pilih sinonim AKTUAL dalam konteks berita yang baru terjadi.', 'B', 'Dalam konteks berita, aktual dapat berarti baru atau mutakhir.', null, 'mutakhir', null, null, null),
      ('CARAKA', 'Pilih sinonim kata CARAKA.', 'C', 'Caraka adalah utusan, misalnya orang yang ditugaskan menyampaikan pesan.', null, null, 'utusan', null, null),
      ('MINI', 'Pilih antonim kata MINI.', 'E', 'Mini berarti berukuran kecil, sedangkan jumbo berarti berukuran sangat besar.', null, null, null, null, 'jumbo'),
      ('MAYA', 'Pilih antonim kata MAYA.', 'C', 'Maya berarti semu atau tidak nyata. Lawan katanya adalah nyata.', null, null, 'nyata', null, null),
      ('SWADESI', 'Pilih padanan makna SWADESI.', 'C', 'Swadesi adalah gerakan yang menganjurkan penggunaan barang buatan bangsa sendiri.', null, null, 'gerakan memakai barang buatan bangsa sendiri', null, null),
      ('AWAM', 'Pilih antonim kata AWAM.', 'A', 'Orang awam tidak memiliki keahlian khusus pada bidang yang dibicarakan. Lawan yang tepat adalah ahli.', 'ahli', 'pengamat', 'penonton', 'peserta', null),
      ('LOKA', 'Pilih sinonim kata LOKA.', 'E', 'Dalam makna yang dimaksud, loka berarti tempat.', null, 'jadwal', 'rencana', null, 'tempat'),
      ('KONSTAN', 'Pilih sinonim kata KONSTAN.', 'B', 'Besaran yang konstan memiliki nilai tetap.', null, 'tetap', null, null, null),
      ('INSENTIF', 'Pilih sinonim kata INSENTIF.', 'D', 'Insentif adalah perangsang yang diberikan untuk mendorong tindakan atau meningkatkan kinerja.', null, 'utang', 'denda', 'perangsang', 'potongan'),
      ('MAKAR', 'Pilih sinonim MAKAR dalam konteks siasat untuk memperdaya.', 'C', 'Dalam konteks siasat untuk memperdaya, makar berarti tipu muslihat.', null, null, 'tipu muslihat', 'berunding', 'janji'),
      ('JOMPO', 'Pilih antonim JOMPO dalam konteks usia.', 'E', 'Jompo berarti tua dan lemah. Dalam konteks usia, lawan katanya adalah muda.', null, null, null, null, 'muda'),
      ('KONSULTAN', 'Pilih sinonim kata KONSULTAN.', 'D', 'Konsultan memberi nasihat atau pertimbangan, khususnya dalam bidang keahliannya.', null, 'pelanggan', null, 'penasihat', 'saksi'),
      ('MISTERI', 'Pilih sinonim kata MISTERI.', 'B', 'Misteri adalah sesuatu yang belum diketahui atau sulit dijelaskan, seperti sebuah teka-teki.', null, 'teka-teki', null, null, null),
      ('DONASI', 'Pilih sinonim kata DONASI.', 'E', 'Donasi berarti sumbangan, biasanya berupa uang atau barang.', 'tagihan', null, null, null, 'sumbangan')
  )
  update public.questions q
  set question_text = c.prompt,
      correct_option = c.answer,
      explanation = c.explanation,
      option_a = coalesce(c.option_a, q.option_a),
      option_b = coalesce(c.option_b, q.option_b),
      option_c = coalesce(c.option_c, q.option_c),
      option_d = coalesce(c.option_d, q.option_d),
      option_e = coalesce(c.option_e, q.option_e)
  from corrections c
  cross join public.practice_sections s
  join public.exam_sets e on e.id = s.exam_set_id
  join public.exam_types t on t.id = e.exam_type_id
  join public.exam_programs p on p.id = t.program_id
  where q.section_id = s.id
    and p.code = 'tes-kemala'
    and t.code = 'nst-1'
    and e.set_number = 1
    and s.slug = 'verbal'
    and upper(btrim(q.question_text)) = c.word;

  commit;
