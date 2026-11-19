update public.exam_programs
set name = 'Tryout SMA Kemala Bhayangkara',
    description = 'Simulasi tes seleksi masuk SMA Kemala Bhayangkara.',
    updated_at = now()
where code = 'tes-kemala'
  and (name, description) is distinct from (
    'Tryout SMA Kemala Bhayangkara',
    'Simulasi tes seleksi masuk SMA Kemala Bhayangkara.'
  );
