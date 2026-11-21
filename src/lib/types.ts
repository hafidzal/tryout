export type OptionKey = "A" | "B" | "C" | "D" | "E";
export type PracticeQuestion = {
  id: string;
  question_text: string;
  question_image_url: string | null;
  option_a: string;
  option_b: string;
  option_c: string;
  option_d: string;
  option_e: string;
};
export type ReviewQuestion = PracticeQuestion & {
  selected_option: OptionKey | null;
  correct_option: OptionKey | null;
  explanation: string | null;
};
export type Section = {
  id: string;
  slug: string;
  title: string;
  description: string;
  recommended_minutes: number;
};
export type ExamProgram = {
  id: string;
  code: string;
  name: string;
  description: string | null;
  sort_order: number;
};
export type ExamSet = {
  id: string;
  exam_type_id: string;
  set_number: number;
  code: string;
  title: string;
  description: string | null;
  sort_order: number;
};
export type ExamTypeWithSets = {
  id: string;
  program_id: string;
  code: string;
  name: string;
  description: string | null;
  sort_order: number;
  sets: ExamSet[];
};
export type ExamProgramCatalog = { program: ExamProgram; types: ExamTypeWithSets[] };
export type ExamSetSection = Section & {
  exam_set_id: string;
  order_index: number;
  question_count: number;
};
