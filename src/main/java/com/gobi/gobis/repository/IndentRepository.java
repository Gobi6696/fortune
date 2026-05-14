package com.gobi.gobis.repository;

import com.gobi.gobis.model.Indent;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface IndentRepository extends JpaRepository<Indent, Long> {
}
