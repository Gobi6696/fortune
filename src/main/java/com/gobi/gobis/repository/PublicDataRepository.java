package com.gobi.gobis.repository;

import com.gobi.gobis.model.PublicData;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

@Repository
public interface PublicDataRepository extends JpaRepository<PublicData, Long> {
    
    @Query("SELECT p FROM PublicData p WHERE " +
           "LOWER(p.name) LIKE LOWER(CONCAT('%', :query, '%')) OR " +
           "p.phone LIKE CONCAT('%', :query, '%') OR " +
           "LOWER(p.city) LIKE LOWER(CONCAT('%', :query, '%'))")
    Page<PublicData> searchPublicData(@Param("query") String query, Pageable pageable);
}
